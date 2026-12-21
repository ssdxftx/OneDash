import 'dart:io';

import 'package:uuid/uuid.dart';

import '../../core/network/dio_client.dart';
import '../../domain/entities/app_migration_plan.dart';
import '../../domain/entities/data_migration_plan.dart';
import '../api/backup_api.dart';
import '../api/container_api.dart';
import '../api/task_waiter.dart';
import '../dto/backup/backup_record_dto.dart';
import '../dto/container/container_search_dto.dart';
import 'migration_transfer.dart';

class ContainerMigrationException implements Exception {
  const ContainerMigrationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ContainerMigrationService {
  ContainerMigrationService({
    required DioClient sourceClient,
    required DioClient targetClient,
    required Directory tempDir,
  }) : _sourceContainerApi = ContainerApi(sourceClient),
       _targetContainerApi = ContainerApi(targetClient),
       _sourceBackupApi = BackupApi(sourceClient),
       _targetBackupApi = BackupApi(targetClient),
       _sourceWaiter = TaskWaiter(
         sourceClient,
         interval: const Duration(seconds: 2),
         maxAttempts: 900,
       ),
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
  final TaskWaiter _sourceWaiter;
  final TaskWaiter _targetWaiter;
  final MigrationTransfer _transfer;

  static const _uuid = Uuid();

  Future<List<ContainerMigrationPlan>> scan() async {
    final source = await _fetchContainers(_sourceContainerApi);
    final target = await _fetchContainers(_targetContainerApi);
    final plans = <ContainerMigrationPlan>[];
    for (final container in source) {
      plans.add(_planContainer(container, target));
    }
    plans.sort((a, b) => a.source.name.compareTo(b.source.name));
    return plans;
  }

  Future<ContainerMigrationResult> migrate(
    ContainerMigrationPlan plan, {
    ContainerMigrationOptions options = const ContainerMigrationOptions(),
    void Function(MigrationProgress progress)? onProgress,
  }) async {
    if (!plan.canRunWith(options)) {
      throw const ContainerMigrationException(
        'The migration plan has blocking issues.',
      );
    }
    final source = plan.source;
    if (plan.targetContainer != null && !options.allowNameConflict) {
      throw ContainerMigrationException(
        'Target already has a container named ${source.name}.',
      );
    }
    final runId = _uuid.v4();
    final backupTaskId = _uuid.v4();
    final stopTaskId = _uuid.v4();
    final startTaskId = _uuid.v4();
    final recoverTaskId = _uuid.v4();
    final targetUploadDir = await _transfer.targetUploadDir(runId);
    final recordFileName =
        '$runId-${MigrationTransfer.safeFileName(source.name)}.tar.gz';
    final localFile = await _transfer.localFile(recordFileName);

    try {
      final stopSource =
          options.stopSourceForBackup &&
          source.state.toLowerCase() == 'running';
      if (stopSource) {
        await _operateSource(source.name, 'stop', stopTaskId);
      }
      BackupRecordDto record;
      try {
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.backingUp),
        );
        await _sourceBackupApi.backupContainer(
          name: source.name,
          detailName: '',
          secret: '',
          taskID: backupTaskId,
          description: 'OneDash migration $runId',
          stopBefore: false,
        );
        record = await _transfer.waitForBackupRecord(
          type: 'container',
          name: source.name,
          detailName: '',
          taskID: backupTaskId,
          subject: 'Backup container ${source.name}',
        );
      } finally {
        if (stopSource) {
          await _operateSource(source.name, 'start', startTaskId);
        }
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.downloading),
      );
      await _transfer.downloadRecord(record: record, localFile: localFile);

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
        type: 'container',
        name: source.name,
        detailName: '',
        file: '$targetUploadDir/$recordFileName',
        secret: '',
        taskID: recoverTaskId,
        timeout: 1800,
      );
      await _targetWaiter.waitFor(
        recoverTaskId,
        subject: 'Recover container ${source.name}',
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.verifying),
      );
      final target = await _findTargetContainer(source.name);
      if (target == null) {
        throw ContainerMigrationException(
          'Target container ${source.name} was not found after recovery.',
        );
      }
      if (target.name != source.name) {
        throw ContainerMigrationException(
          'Target container name ${target.name} does not match ${source.name}.',
        );
      }

      onProgress?.call(const MigrationProgress(stage: MigrationStage.cleaning));
      await _transfer.cleanup(
        localFile: localFile,
        targetFilePath: '$targetUploadDir/$recordFileName',
        targetUploadDir: targetUploadDir,
      );
      onProgress?.call(const MigrationProgress(stage: MigrationStage.done));
      return ContainerMigrationResult(
        targetName: target.name,
        recordFileName: record.fileName,
      );
    } finally {
      try {
        if (await localFile.exists()) await localFile.delete();
      } catch (_) {}
    }
  }

  ContainerMigrationPlan _planContainer(
    ContainerItemDto source,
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
    if (source.isFromApp) {
      issues.add(
        const MigrationIssue(
          code: 'source_app_container_unsupported',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    if (source.isFromCompose) {
      issues.add(
        const MigrationIssue(
          code: 'source_compose_container_unsupported',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    final target = targetContainers
        .where((container) => container.name == source.name)
        .firstOrNull;
    if (target != null) {
      issues.add(
        MigrationIssue(
          code: 'target_name_conflict',
          severity: MigrationSeverity.blocking,
          subject: source.name,
        ),
      );
      if (target.isFromApp) {
        issues.add(
          MigrationIssue(
            code: 'target_app_container_conflict',
            severity: MigrationSeverity.blocking,
            subject: source.name,
          ),
        );
      }
      if (target.isFromCompose) {
        issues.add(
          MigrationIssue(
            code: 'target_compose_container_conflict',
            severity: MigrationSeverity.blocking,
            subject: source.name,
          ),
        );
      }
    }
    return ContainerMigrationPlan(
      source: source,
      targetContainer: target,
      issues: issues,
    );
  }

  Future<void> _operateSource(
    String name,
    String operation,
    String taskID,
  ) async {
    await _sourceContainerApi.operateContainer(
      names: [name],
      operation: operation,
      taskID: taskID,
    );
    await _sourceWaiter.waitFor(taskID, subject: '$operation $name');
  }

  Future<ContainerItemDto?> _findTargetContainer(String name) async {
    for (var attempt = 0; attempt < 20; attempt++) {
      final result = await _targetContainerApi.searchContainers(
        page: 1,
        pageSize: 100,
        name: name,
      );
      final match = result.items
          .where((container) => container.name == name)
          .firstOrNull;
      if (match != null) return match;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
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
