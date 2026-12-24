import 'dart:io';

import 'package:uuid/uuid.dart';

import '../../core/network/dio_client.dart';
import '../../domain/entities/app_migration_plan.dart';
import '../../domain/entities/data_migration_plan.dart';
import '../api/backup_api.dart';
import '../api/container_api.dart';
import '../api/task_waiter.dart';
import '../dto/backup/backup_record_search_req.dart';
import '../dto/container/container_compose_dto.dart';
import '../dto/container/container_search_dto.dart';
import 'migration_archive.dart';
import 'migration_transfer.dart';

class ComposeMigrationException implements Exception {
  const ComposeMigrationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ComposeMigrationService {
  ComposeMigrationService({
    required DioClient sourceClient,
    required DioClient targetClient,
    required Directory tempDir,
  }) : _sourceContainerApi = ContainerApi(sourceClient),
       _targetContainerApi = ContainerApi(targetClient),
       _sourceBackupApi = BackupApi(sourceClient),
       _targetBackupApi = BackupApi(targetClient),
       _targetWaiter = TaskWaiter(
         targetClient,
         interval: const Duration(seconds: 2),
         maxAttempts: 900,
       ),
       _transfer = MigrationTransfer(
         sourceClient: sourceClient,
         targetClient: targetClient,
         tempDir: tempDir,
       );

  final ContainerApi _sourceContainerApi;
  final ContainerApi _targetContainerApi;
  final BackupApi _sourceBackupApi;
  final BackupApi _targetBackupApi;
  final TaskWaiter _targetWaiter;
  final MigrationTransfer _transfer;

  static const _uuid = Uuid();

  Future<List<ComposeMigrationPlan>> scan() async {
    final source = await _fetchComposes(_sourceContainerApi);
    final target = await _fetchComposes(_targetContainerApi);
    final targetContainers = await _fetchContainers(_targetContainerApi);
    final plans = source
        .map((compose) => _planCompose(compose, target, targetContainers))
        .toList(growable: false);
    return plans..sort((a, b) => a.source.name.compareTo(b.source.name));
  }

  Future<ComposeMigrationResult> migrate(
    ComposeMigrationPlan plan, {
    ComposeMigrationOptions options = const ComposeMigrationOptions(),
    void Function(MigrationProgress progress)? onProgress,
  }) async {
    if (!plan.canRunWith(options)) {
      throw const ComposeMigrationException(
        'The migration plan has blocking issues.',
      );
    }
    final source = plan.source;
    if (plan.targetCompose != null && !options.allowNameConflict) {
      throw ComposeMigrationException(
        'Target already has a Compose project named ${source.name}.',
      );
    }
    final runId = _uuid.v4();
    final backupTaskId = _uuid.v4();
    final recoverTaskId = _uuid.v4();
    final targetUploadDir = await _transfer.targetUploadDir(runId);
    final recordFileName =
        '$runId-${MigrationTransfer.safeFileName(source.name)}.tar.gz';
    final localFile = await _transfer.localFile(recordFileName);

    try {
      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.backingUp),
      );
      await _sourceBackupApi.backupCompose(
        name: source.name,
        secret: '',
        taskID: backupTaskId,
        description: 'OneDash migration $runId',
        stopBefore: options.stopSourceForBackup,
      );
      final record = await _transfer.waitForBackupRecord(
        type: 'compose',
        name: source.name,
        detailName: '',
        taskID: backupTaskId,
        subject: 'Backup Compose project ${source.name}',
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.downloading),
      );
      await _transfer.downloadRecord(record: record, localFile: localFile);
      await MigrationArchive.rewriteCompose(file: localFile);

      final existingTarget = await _lookupTargetCompose(source.name);
      if (existingTarget != null) {
        if (!options.allowNameConflict) {
          throw ComposeMigrationException(
            'Target already has a Compose project named ${source.name}.',
          );
        }
        final sourcePath = source.path.trim();
        final targetPath = existingTarget.path.trim();
        if (sourcePath.isNotEmpty &&
            targetPath.isNotEmpty &&
            sourcePath != targetPath) {
          throw ComposeMigrationException(
            'Target Compose path $targetPath differs from source path $sourcePath.',
          );
        }
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.backingUpTargetDatabase),
        );
        await _backupTargetCompose(existingTarget.name);
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.uploading),
      );
      await _transfer.uploadFile(
        file: localFile,
        targetDir: targetUploadDir,
        fileName: recordFileName,
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.recovering),
      );
      await _targetBackupApi.recoverByUpload(
        downloadAccountID: 1,
        type: 'compose',
        name: source.name,
        detailName: '',
        file: '$targetUploadDir/$recordFileName',
        secret: '',
        taskID: recoverTaskId,
        timeout: 1800,
      );
      await _targetWaiter.waitFor(
        recoverTaskId,
        subject: 'Recover Compose project ${source.name}',
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.verifying),
      );
      final target = await _findTargetCompose(source.name);
      if (target == null) {
        throw ComposeMigrationException(
          'Target Compose project ${source.name} was not found after recovery.',
        );
      }

      onProgress?.call(const MigrationProgress(stage: MigrationStage.cleaning));
      await _transfer.cleanup(
        localFile: localFile,
        targetFilePath: '$targetUploadDir/$recordFileName',
        targetUploadDir: targetUploadDir,
      );
      onProgress?.call(const MigrationProgress(stage: MigrationStage.done));
      return ComposeMigrationResult(
        targetName: target.name,
        recordFileName: record.fileName,
      );
    } finally {
      try {
        if (await localFile.exists()) await localFile.delete();
      } catch (_) {}
    }
  }

  ComposeMigrationPlan _planCompose(
    ContainerComposeDto source,
    List<ContainerComposeDto> targetComposes,
    List<ContainerItemDto> targetContainers,
  ) {
    final issues = <MigrationIssue>[];
    if (source.name.isEmpty) {
      issues.add(
        const MigrationIssue(
          code: 'source_name_missing',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    if (source.path.isEmpty &&
        source.configFile.isEmpty &&
        source.workdir.isEmpty) {
      issues.add(
        const MigrationIssue(
          code: 'source_compose_path_missing',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    final target = targetComposes
        .where((compose) => compose.name == source.name)
        .firstOrNull;
    if (target != null) {
      issues.add(
        MigrationIssue(
          code: 'target_name_conflict',
          severity: MigrationSeverity.blocking,
          subject: source.name,
        ),
      );
      final sourcePath = source.path.trim();
      final targetPath = target.path.trim();
      if (sourcePath.isNotEmpty &&
          targetPath.isNotEmpty &&
          sourcePath != targetPath) {
        issues.add(
          MigrationIssue(
            code: 'target_compose_path_mismatch',
            severity: MigrationSeverity.blocking,
            subject: targetPath,
          ),
        );
      }
    }
    final targetComposeContainers =
        target?.containers?.map((item) => item.name).toSet() ??
        const <String>{};
    final targetContainerNames = targetContainers
        .map((container) => container.name)
        .toSet();
    for (final container
        in source.containers ?? const <ContainerComposeItemDto>[]) {
      if (container.name.isEmpty) continue;
      if (targetContainerNames.contains(container.name) &&
          !targetComposeContainers.contains(container.name)) {
        issues.add(
          MigrationIssue(
            code: 'target_container_conflict',
            severity: MigrationSeverity.blocking,
            subject: container.name,
          ),
        );
      }
    }
    return ComposeMigrationPlan(
      source: source,
      targetCompose: target,
      issues: issues,
    );
  }

  Future<ContainerComposeDto?> _lookupTargetCompose(String name) async {
    final result = await _targetContainerApi.searchCompose(
      info: name,
      page: 1,
      pageSize: 100,
    );
    return result.items.where((compose) => compose.name == name).firstOrNull;
  }

  Future<void> _backupTargetCompose(String name) async {
    final taskId = _uuid.v4();
    await _targetBackupApi.backupCompose(
      name: name,
      secret: '',
      taskID: taskId,
      description: 'OneDash pre-migration backup of $name',
      stopBefore: false,
    );
    for (var attempt = 0; attempt < 300; attempt++) {
      final page = await _targetBackupApi.searchRecords(
        BackupRecordSearchReq(
          page: 1,
          pageSize: 50,
          type: 'compose',
          name: name,
          detailName: '',
        ),
      );
      final record = page.items
          .where((item) => item.taskID == taskId)
          .firstOrNull;
      if (record != null) {
        final status = record.status.toLowerCase();
        if (status == 'success') return;
        if (status == 'failed' || status == 'error') {
          throw ComposeMigrationException(
            'Target Compose backup $name failed: ${record.message}',
          );
        }
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw ComposeMigrationException(
      'Target Compose backup $name timed out.',
    );
  }

  Future<ContainerComposeDto?> _findTargetCompose(String name) async {
    for (var attempt = 0; attempt < 20; attempt++) {
      final match = await _lookupTargetCompose(name);
      if (match != null) return match;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
  }

  Future<List<ContainerComposeDto>> _fetchComposes(ContainerApi api) async {
    final result = <ContainerComposeDto>[];
    var page = 1;
    while (true) {
      final current = await api.searchCompose(page: page, pageSize: 100);
      result.addAll(current.items);
      if (current.items.isEmpty || result.length >= current.total) break;
      page++;
    }
    return result;
  }

  Future<List<ContainerItemDto>> _fetchContainers(ContainerApi api) async {
    final result = <ContainerItemDto>[];
    var page = 1;
    while (true) {
      final current = await api.searchContainers(
        page: page,
        pageSize: 100,
        state: 'all',
      );
      result.addAll(current.items);
      if (current.items.isEmpty || result.length >= current.total) break;
      page++;
    }
    return result;
  }
}
