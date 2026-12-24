import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

import '../../core/network/dio_client.dart';
import '../../domain/entities/app_migration_plan.dart';
import '../api/app_api.dart';
import '../api/backup_api.dart';
import '../api/database_api.dart';
import '../api/file_api.dart';
import '../api/task_waiter.dart';
import '../dto/app/app_detail_dto.dart';
import '../dto/app/app_install_req.dart';
import '../dto/app/app_installed_dto.dart';
import '../dto/app/app_installed_params_dto.dart';
import '../dto/app/app_installed_search_req.dart';
import '../dto/app/app_install_config_dto.dart';
import '../dto/app/app_installed_info_dto.dart';
import '../dto/backup/backup_record_dto.dart';

class AppMigrationException implements Exception {
  const AppMigrationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AppMigrationService {
  AppMigrationService({
    required DioClient sourceClient,
    required DioClient targetClient,
    required Directory tempDir,
  }) : _tempDir = tempDir,
       _sourceAppApi = AppApi(sourceClient),
       _targetAppApi = AppApi(targetClient),
       _sourceBackupApi = BackupApi(sourceClient),
       _targetBackupApi = BackupApi(targetClient),
       _sourceFileApi = FileApi(sourceClient),
       _targetFileApi = FileApi(targetClient),
       _targetDatabaseApi = DatabaseApi(targetClient),
       _targetWaiter = TaskWaiter(
         targetClient,
         interval: const Duration(seconds: 2),
         maxAttempts: 900,
       );

  final Directory _tempDir;
  final AppApi _sourceAppApi;
  final AppApi _targetAppApi;
  final BackupApi _sourceBackupApi;
  final BackupApi _targetBackupApi;
  final FileApi _sourceFileApi;
  final FileApi _targetFileApi;
  final DatabaseApi _targetDatabaseApi;
  final TaskWaiter _targetWaiter;

  static const _transferTimeout = Duration(minutes: 10);
  static const _chunkSize = 5 * 1024 * 1024;
  static const _maxSingleFileSize = 10 * 1024 * 1024;
  static const _uuid = Uuid();

  Future<MigrationPlan> scan() async {
    final sourceApps = await _fetchInstalledApps(_sourceAppApi);
    final targetApps = await _fetchInstalledApps(_targetAppApi);
    final plans = <MigrationAppPlan>[];
    for (final source in sourceApps) {
      plans.add(await _planApp(source, targetApps, sourceApps));
    }
    plans.sort((a, b) => a.source.name.compareTo(b.source.name));
    return MigrationPlan(apps: _orderByDependencies(plans));
  }

  Future<MigrationAppResult> migrate(
    MigrationAppPlan plan, {
    MigrationOptions options = const MigrationOptions(),
    void Function(MigrationProgress progress)? onProgress,
  }) async {
    if (!plan.canRunWith(options)) {
      throw const AppMigrationException(
        'The migration plan has blocking issues.',
      );
    }
    final source = plan.source;
    final sourceInfo = plan.sourceInfo;
    final sourceParams = plan.sourceParams;
    final targetDetail = plan.targetDetail;
    final targetConfig = plan.targetConfig;
    if (sourceInfo == null ||
        sourceParams == null ||
        targetDetail == null ||
        targetConfig == null) {
      throw const AppMigrationException('The migration plan is incomplete.');
    }
    if (plan.targetInstalled != null && !options.allowNameConflict) {
      throw AppMigrationException(
        'Target already has an app named ${source.name}.',
      );
    }

    final runId = _uuid.v4();
    final installTaskId = _uuid.v4();
    final backupTaskId = _uuid.v4();
    final recoverTaskId = _uuid.v4();
    final targetLocalDir = await _targetBackupApi.getLocalDir();
    if (targetLocalDir.isEmpty) {
      throw const AppMigrationException(
        'The target server has no local backup directory.',
      );
    }
    final targetUploadDir = '$targetLocalDir/onedash-migration/$runId';
    final recordFileName = '$runId-${_safeFileName(source.name)}.tar.gz';
    final localFile = File(
      '${_tempDir.path}/onedash-migration/$recordFileName',
    );
    await localFile.parent.create(recursive: true);

    try {
      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.backingUp),
      );
      final stopSource =
          options.stopSourceForBackup &&
          !_isDatabaseServer(plan.sourceKey, source.appType) &&
          source.status.toLowerCase() == 'running';
      if (stopSource) {
        await _sourceAppApi.stopInstalled(
          installId: source.id,
          detailId: source.appDetailId,
        );
      }
      BackupRecordDto? record;
      try {
        record = await _sourceBackupApi.backupApp(
          name: plan.sourceKey,
          detailName: source.name,
          secret: '',
          taskID: backupTaskId,
          description: 'OneDash migration $runId',
          isImmediate: true,
          timeout: _transferTimeout,
        );
      } finally {
        if (stopSource) {
          await _sourceAppApi.startInstalled(
            installId: source.id,
            detailId: source.appDetailId,
          );
        }
      }
      if (record == null || record.status.toLowerCase() != 'success') {
        throw AppMigrationException(
          'Source backup failed: ${record?.message ?? 'no record returned'}.',
        );
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.downloading),
      );
      final remotePath = await _sourceBackupApi.downloadRecord(
        downloadAccountID: record.downloadAccountID <= 0
            ? 1
            : record.downloadAccountID,
        fileDir: record.fileDir,
        fileName: record.fileName,
        timeout: _transferTimeout,
      );
      await _sourceFileApi.downloadFile(
        path: remotePath,
        savePath: localFile.path,
        options: Options(
          receiveTimeout: _transferTimeout,
          sendTimeout: _transferTimeout,
        ),
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.uploading),
      );
      await _uploadToTarget(localFile, targetUploadDir, recordFileName);

      if (plan.issues.any(
        (issue) => issue.code == 'target_database_conflict',
      )) {
        if (!options.allowDatabaseOverwrite) {
          throw const AppMigrationException(
            'The target database conflict requires advanced mode.',
          );
        }
        await _backupTargetDatabases(plan, runId, onProgress: onProgress);
      }

      // Do not mutate the target until the source backup has been downloaded
      // and uploaded successfully and any conflicting target databases have
      // been backed up.
      if (options.allowNameConflict) {
        final targetInstalled = plan.targetInstalled;
        if (targetInstalled != null) {
          onProgress?.call(
            const MigrationProgress(
              stage: MigrationStage.backingUpTargetDatabase,
              detail: 'Backing up conflicting target app',
            ),
          );
          await _backupTargetApp(targetInstalled, runId);
        }
        onProgress?.call(
          const MigrationProgress(
            stage: MigrationStage.installingTarget,
            detail: 'Removing conflicting target app',
          ),
        );
        await _removeConflictingTargetApp(plan);
      }
      if (plan.targetDatabaseApp == null &&
          options.allowDatabaseInstall &&
          plan.targetDatabaseDetail != null &&
          plan.targetDatabaseConfig != null) {
        onProgress?.call(
          const MigrationProgress(
            stage: MigrationStage.installingTargetDatabase,
            detail: 'Installing target database service',
          ),
        );
        await _installTargetDatabase(plan);
      }
      onProgress?.call(
        const MigrationProgress(
          stage: MigrationStage.installingTarget,
          detail: 'Installing target app',
        ),
      );
      final installReq = _buildInstallReq(
        plan,
        targetConfig,
        targetDetail.key.isNotEmpty ? targetDetail.key : plan.sourceKey,
        installTaskId,
        options,
      );
      await _targetAppApi.installApp(installReq);
      await _targetWaiter.waitFor(
        installTaskId,
        subject: 'Install ${source.name}',
      );
      final installed = await _findInstalledApp(source.name);
      if (installed == null) {
        throw AppMigrationException(
          'Target app ${source.name} was not found after installation.',
        );
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.recovering),
      );
      await _targetBackupApi.recoverByUpload(
        downloadAccountID: 1,
        type: 'app',
        name: plan.sourceKey,
        detailName: source.name,
        file: '$targetUploadDir/$recordFileName',
        secret: '',
        taskID: recoverTaskId,
        timeout: 1800,
      );
      await _targetWaiter.waitFor(
        recoverTaskId,
        subject: 'Recover ${source.name}',
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.verifying),
      );
      final targetInfo = await _targetAppApi.getInstalledInfo(installed.id);
      if (targetInfo.status.toLowerCase() != 'running') {
        throw AppMigrationException(
          'Target app ${source.name} is not running after recovery '
          '(${targetInfo.status}).',
        );
      }

      onProgress?.call(const MigrationProgress(stage: MigrationStage.cleaning));
      await _cleanup(
        localFile: localFile,
        targetFilePath: '$targetUploadDir/$recordFileName',
        targetUploadDir: targetUploadDir,
      );
      onProgress?.call(const MigrationProgress(stage: MigrationStage.done));
      return MigrationAppResult(
        targetInstallId: installed.id,
        recordFileName: record.fileName,
      );
    } finally {
      // The local temp file is always safe to remove. Target files are kept
      // on failure for manual inspection and cleanup.
      try {
        if (await localFile.exists()) await localFile.delete();
      } catch (_) {}
    }
  }

  Future<MigrationAppPlan> _planApp(
    AppInstalledDto source,
    List<AppInstalledDto> targetApps,
    List<AppInstalledDto> sourceApps,
  ) async {
    final issues = <MigrationIssue>[];
    final sourceKey = source.appKey.isNotEmpty ? source.appKey : source.name;
    final targetInstalled = targetApps
        .where((app) => app.name == source.name)
        .firstOrNull;
    if (targetInstalled != null) {
      issues.add(
        MigrationIssue(
          code: 'target_name_conflict',
          severity: MigrationSeverity.blocking,
          subject: source.name,
        ),
      );
    }

    AppInstalledInfoDto? sourceInfo;
    try {
      sourceInfo = await _sourceAppApi.getInstalledInfo(source.id);
    } catch (_) {
      issues.add(
        const MigrationIssue(
          code: 'source_info_unavailable',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    AppInstalledParamsDto? sourceParams;
    try {
      sourceParams = await _sourceAppApi.getInstalledParams(source.id);
    } catch (_) {
      issues.add(
        const MigrationIssue(
          code: 'source_params_unavailable',
          severity: MigrationSeverity.blocking,
        ),
      );
    }

    AppDetailDto? targetDetail;
    try {
      targetDetail = await _targetAppApi.getAppDetail(sourceKey);
    } catch (_) {
      issues.add(
        MigrationIssue(
          code: 'target_app_missing',
          severity: MigrationSeverity.blocking,
          subject: sourceKey,
        ),
      );
    }

    AppInstallConfigDto? targetConfig;
    String? targetVersion;
    if (targetDetail != null) {
      if (!targetDetail.versions.contains(source.version)) {
        issues.add(
          MigrationIssue(
            code: 'version_mismatch',
            severity: MigrationSeverity.blocking,
            subject: source.version,
          ),
        );
        targetVersion = targetDetail.versions.isNotEmpty
            ? targetDetail.versions.first
            : null;
      } else {
        targetVersion = source.version;
      }
      if (targetVersion != null) {
        try {
          targetConfig = await _targetAppApi.getAppInstallConfig(
            targetDetail.id,
            targetVersion,
          );
        } catch (_) {
          issues.add(
            const MigrationIssue(
              code: 'target_install_config_missing',
              severity: MigrationSeverity.blocking,
            ),
          );
        }
      } else {
        issues.add(
          const MigrationIssue(
            code: 'target_install_config_missing',
            severity: MigrationSeverity.blocking,
          ),
        );
      }
    }

    final env = sourceInfo?.env ?? const <String, String>{};
    final dbHostName = env['PANEL_DB_HOST_NAME'] ?? '';
    final paramMap = <String, dynamic>{
      if (sourceParams != null)
        for (final field in sourceParams.params) field.key: field.value,
    };
    if (targetConfig != null) {
      for (final field in targetConfig.params.formFields) {
        final isPanelDatabaseEndpoint =
            field.envKey == 'PANEL_DB_HOST' ||
            field.envKey == 'PANEL_DB_PORT';
        final hasSource = isPanelDatabaseEndpoint
            ? dbHostName.trim().isNotEmpty
            : (env[field.envKey]?.trim().isNotEmpty ?? false) ||
                  (paramMap[field.envKey]?.toString().trim().isNotEmpty ??
                      false);
        final hasDefault =
            field.defaultValue != null &&
            field.defaultValue.toString().isNotEmpty;
        if (field.required && !hasSource && !hasDefault) {
          issues.add(
            MigrationIssue(
              code: 'missing_required_param',
              severity: MigrationSeverity.blocking,
              subject: field.envKey,
            ),
          );
        }
      }
    }

    if (_isDatabaseServer(sourceKey, source.appType)) {
      issues.add(
        MigrationIssue(
          code: 'database_server_unsupported',
          severity: MigrationSeverity.blocking,
          subject: source.name,
        ),
      );
    }
    if (sourceParams?.hostMode == true) {
      issues.add(
        const MigrationIssue(
          code: 'host_network_unsupported',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    if (sourceParams?.gpuConfig == true) {
      issues.add(
        const MigrationIssue(
          code: 'gpu_unsupported',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    if (sourceParams?.editCompose == true) {
      issues.add(
        const MigrationIssue(
          code: 'custom_compose_unsupported',
          severity: MigrationSeverity.blocking,
        ),
      );
    }

    final databases = <String>{};
    final dbName =
        env['PANEL_DB_NAME'] ??
        env['DB_NAME'] ??
        paramMap['DB_NAME']?.toString() ??
        '';
    if (dbName.isNotEmpty) {
      if (!source.linkDB) {
        issues.add(
          MigrationIssue(
            code: 'external_database_unsupported',
            severity: MigrationSeverity.blocking,
            subject: dbName,
          ),
        );
      }
      databases.addAll(
        dbName
            .split(',')
            .map((item) => item.trim())
            .where((item) => item.isNotEmpty),
      );
    } else if (source.linkDB) {
      issues.add(
        const MigrationIssue(
          code: 'source_database_name_missing',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    AppInstalledDto? targetDatabaseApp;
    AppDetailDto? targetDatabaseDetail;
    AppInstallConfigDto? targetDatabaseConfig;
    String? targetDatabaseName;
    if (dbHostName.isNotEmpty) {
      final targetDb = targetApps.where(
        (app) => app.name == dbHostName || app.appKey == dbHostName,
      );
      if (targetDb.isEmpty) {
        final sourceDbApp = sourceApps
            .where((app) => app.name == dbHostName || app.appKey == dbHostName)
            .firstOrNull;
        if (sourceDbApp == null) {
          issues.add(
            MigrationIssue(
              code: 'target_database_install_unavailable',
              severity: MigrationSeverity.blocking,
              subject: dbHostName,
            ),
          );
        } else {
          final dbKey = sourceDbApp.appKey.isNotEmpty
              ? sourceDbApp.appKey
              : sourceDbApp.name;
          try {
            final detail = await _targetAppApi.getAppDetail(dbKey);
            if (detail.versions.isEmpty) {
              issues.add(
                MigrationIssue(
                  code: 'target_database_install_unavailable',
                  severity: MigrationSeverity.blocking,
                  subject: dbHostName,
                ),
              );
            } else {
              final version = detail.versions.contains(sourceDbApp.version)
                  ? sourceDbApp.version
                  : detail.versions.first;
              final config = await _targetAppApi.getAppInstallConfig(
                detail.id,
                version,
              );
              targetDatabaseDetail = detail;
              targetDatabaseConfig = config;
              targetDatabaseName = sourceDbApp.name.isNotEmpty
                  ? sourceDbApp.name
                  : dbHostName;
              issues.add(
                MigrationIssue(
                  code: 'target_database_missing',
                  severity: MigrationSeverity.blocking,
                  subject: dbHostName,
                ),
              );
            }
          } catch (_) {
            issues.add(
              MigrationIssue(
                code: 'target_database_install_unavailable',
                severity: MigrationSeverity.blocking,
                subject: dbHostName,
              ),
            );
          }
        }
      } else if (databases.isNotEmpty) {
        targetDatabaseApp = targetDb.first;
        targetDatabaseName = targetDb.first.name;
        final dbType = targetDatabaseApp.appKey;
        for (final database in databases) {
          final conflict = await _targetDatabaseExists(
            hostName: targetDatabaseApp.name,
            databaseName: database,
            dbType: dbType,
          );
          if (conflict == true) {
            issues.add(
              MigrationIssue(
                code: 'target_database_conflict',
                severity: MigrationSeverity.blocking,
                subject: database,
              ),
            );
          } else if (conflict == null) {
            issues.add(
              MigrationIssue(
                code: 'target_database_check_failed',
                severity: MigrationSeverity.blocking,
                subject: database,
              ),
            );
          }
        }
      }
    }

    final usesRedis = env.entries.any(
      (entry) => entry.key.contains('REDIS') && entry.value.trim().isNotEmpty,
    );
    if (usesRedis) {
      final targetRedis = targetApps.where((app) {
        final key = app.appKey.toLowerCase();
        return key.contains('redis') ||
            app.name.toLowerCase().contains('redis');
      });
      if (targetRedis.isEmpty) {
        issues.add(
          const MigrationIssue(
            code: 'target_redis_missing',
            severity: MigrationSeverity.blocking,
          ),
        );
      } else {
        issues.add(
          const MigrationIssue(
            code: 'redis_data_not_backed_up',
            severity: MigrationSeverity.warning,
          ),
        );
      }
    }

    final compose = source.dockerCompose.isNotEmpty
        ? source.dockerCompose
        : sourceParams?.dockerCompose ?? '';
    final externalVolumes = compose.contains('volumes:');
    if (externalVolumes) {
      issues.add(
        const MigrationIssue(
          code: 'external_volumes_may_be_skipped',
          severity: MigrationSeverity.warning,
        ),
      );
    }

    int? targetHttpPort;
    if (source.httpPort > 0 &&
        targetApps.any((app) => app.httpPort == source.httpPort)) {
      issues.add(
        MigrationIssue(
          code: 'port_conflict',
          severity: MigrationSeverity.blocking,
          subject: source.httpPort.toString(),
        ),
      );
      targetHttpPort = _findAvailablePort(targetApps, source.httpPort);
    }
    int? targetHttpsPort;
    if (source.httpsPort > 0 &&
        targetApps.any((app) => app.httpsPort == source.httpsPort)) {
      issues.add(
        MigrationIssue(
          code: 'port_conflict',
          severity: MigrationSeverity.blocking,
          subject: source.httpsPort.toString(),
        ),
      );
      targetHttpsPort = _findAvailablePort(targetApps, source.httpsPort);
    }

    return MigrationAppPlan(
      source: source,
      targetInstalled: targetInstalled,
      targetDetail: targetDetail,
      targetConfig: targetConfig,
      targetVersion: targetVersion,
      targetDatabaseApp: targetDatabaseApp,
      targetDatabaseDetail: targetDatabaseDetail,
      targetDatabaseConfig: targetDatabaseConfig,
      targetDatabaseName: targetDatabaseName,
      targetHttpPort: targetHttpPort,
      targetHttpsPort: targetHttpsPort,
      sourceInfo: sourceInfo,
      sourceParams: sourceParams,
      dataScope: MigrationDataScope(
        databases: databases.toList(),
        redis: usesRedis,
        externalVolumes: externalVolumes,
      ),
      issues: issues,
    );
  }

  Future<bool?> _targetDatabaseExists({
    required String hostName,
    required String databaseName,
    required String dbType,
  }) async {
    if (dbType.isEmpty) return null;
    try {
      final normalizedType = dbType.toLowerCase();
      final page = switch (normalizedType) {
        _ when normalizedType.contains('postgres') =>
          await _targetDatabaseApi.searchPgDatabases(
            database: hostName,
            pageSize: 100,
            info: databaseName,
          ),
        _ when normalizedType.contains('mongo') =>
          await _targetDatabaseApi.searchMongoDatabases(
            database: hostName,
            pageSize: 100,
            info: databaseName,
          ),
        _ => await _targetDatabaseApi.searchDatabases(
          database: hostName,
          pageSize: 100,
          info: databaseName,
        ),
      };
      return page.items.any((item) => item.name == databaseName);
    } catch (_) {
      return null;
    }
  }

  int? _findAvailablePort(List<AppInstalledDto> targetApps, int preferred) {
    final used = <int>{
      for (final app in targetApps)
        if (app.httpPort > 0) app.httpPort,
      for (final app in targetApps)
        if (app.httpsPort > 0) app.httpsPort,
    };
    for (var port = preferred + 1; port <= 65535; port++) {
      if (!used.contains(port)) return port;
    }
    return null;
  }

  List<MigrationAppPlan> _orderByDependencies(List<MigrationAppPlan> plans) {
    final byName = {for (final plan in plans) plan.source.name: plan};
    final byKey = {for (final plan in plans) plan.sourceKey: plan};
    final dependencies = <String, Set<String>>{};
    for (final plan in plans) {
      final deps = <String>{};
      final env = plan.sourceInfo?.env ?? const <String, String>{};
      final host = env['PANEL_DB_HOST_NAME'] ?? '';
      if (byName.containsKey(host)) deps.add(host);
      for (final key in plan.source.resourceKeys) {
        final dependency = byName[key] ?? byKey[key];
        if (dependency != null && dependency.source.name != plan.source.name) {
          deps.add(dependency.source.name);
        }
      }
      dependencies[plan.source.name] = deps;
    }

    final result = <MigrationAppPlan>[];
    final visiting = <String>{};
    final visited = <String>{};
    void visit(MigrationAppPlan plan) {
      final name = plan.source.name;
      if (visited.contains(name) || !visiting.add(name)) return;
      for (final dependencyName in dependencies[name] ?? const <String>{}) {
        final dependency = byName[dependencyName];
        if (dependency != null) visit(dependency);
      }
      visiting.remove(name);
      visited.add(name);
      result.add(plan);
    }

    for (final plan in plans) {
      visit(plan);
    }
    return result;
  }

  Future<void> _installTargetDatabase(MigrationAppPlan plan) async {
    final detail = plan.targetDatabaseDetail;
    final config = plan.targetDatabaseConfig;
    final name = plan.targetDatabaseName;
    if (detail == null || config == null || name == null || name.isEmpty) {
      throw const AppMigrationException(
        'The target database service plan is incomplete.',
      );
    }
    final params = <String, dynamic>{};
    for (final field in config.params.formFields) {
      final key = field.envKey;
      if (key.isEmpty) continue;
      final defaultValue = field.defaultValue;
      if (defaultValue != null && defaultValue.toString().isNotEmpty) {
        params[key] = defaultValue;
        continue;
      }
      if (!field.required) continue;
      final firstValue = field.values?.isNotEmpty == true
          ? field.values!.first.value
          : '';
      if (firstValue.isNotEmpty) {
        params[key] = firstValue;
      } else if (key.toUpperCase().contains('PASSWORD')) {
        params[key] = _uuid.v4().replaceAll('-', '');
      } else if (key.toUpperCase().contains('PORT')) {
        params[key] = _defaultDatabasePort(detail.key);
      } else {
        throw AppMigrationException(
          'The target database service requires ${field.envKey} '
          'but offers no default value.',
        );
      }
    }
    for (final field in config.params.formFields) {
      if (field.required &&
          !params.containsKey(field.envKey)) {
        throw AppMigrationException(
          'The target database service requires ${field.envKey}.',
        );
      }
    }
    final taskId = _uuid.v4();
    await _targetAppApi.installApp(
      AppInstallReq(
        appDetailId: config.id,
        params: params,
        name: name,
        version: config.version,
        taskID: taskId,
        advanced: true,
        dockerCompose: config.dockerCompose,
        appID: detail.key,
        appKey: detail.key,
        pullImage: true,
        type: detail.type,
      ),
    );
    await _targetWaiter.waitFor(
      taskId,
      subject: 'Install target database $name',
    );
    final installed = await _findInstalledApp(name);
    if (installed == null) {
      throw AppMigrationException(
        'Target database service $name was not found after installation.',
      );
    }
  }

  int _defaultDatabasePort(String appKey) {
    return switch (appKey.toLowerCase()) {
      'mysql' || 'mariadb' || 'mysql-cluster' => 3306,
      'postgresql' || 'postgresql-cluster' => 5432,
      'mongodb' => 27017,
      'redis' || 'redis-cluster' => 6379,
      _ => 0,
    };
  }

  Future<void> _removeConflictingTargetApp(MigrationAppPlan plan) async {
    final existing = await _findInstalledApp(plan.source.name);
    if (existing == null) return;
    final taskId = _uuid.v4();
    await _targetAppApi.uninstallApp(
      installId: existing.id,
      detailId: existing.appDetailId,
      taskID: taskId,
      forceDelete: true,
      deleteBackup: false,
      deleteImage: false,
      deleteDB: false,
    );
    await _targetWaiter.waitFor(
      taskId,
      subject: 'Remove conflicting target app ${plan.source.name}',
    );
  }

  AppInstallReq _buildInstallReq(
    MigrationAppPlan plan,
    AppInstallConfigDto targetConfig,
    String targetAppKey,
    String taskId,
    MigrationOptions options,
  ) {
    final source = plan.source;
    final sourceInfo = plan.sourceInfo!;
    final sourceParams = plan.sourceParams!;
    final values = <String, dynamic>{
      for (final field in sourceParams.params) field.key: field.value,
      ...sourceInfo.env,
    };
    // The source database address/port belongs to the source panel. Keep
    // the instance name in PANEL_DB_HOST_NAME and pass it as PANEL_DB_HOST so
    // the target backend resolves the same-named target instance and fills
    // in the actual host/port before creating the app-database link.
    values.remove('PANEL_DB_HOST');
    values.remove('PANEL_DB_PORT');
    final params = <String, dynamic>{};
    for (final field in targetConfig.params.formFields) {
      final value = values[field.envKey] ?? field.defaultValue;
      if (value != null) {
        params[field.envKey] = value;
      }
    }
    final dbHostName = sourceInfo.env['PANEL_DB_HOST_NAME'];
    if (dbHostName != null && dbHostName.isNotEmpty) {
      params['PANEL_DB_HOST'] = dbHostName;
      params['PANEL_DB_HOST_NAME'] = dbHostName;
    }
    if (options.allowPortConflict) {
      for (final field in targetConfig.params.formFields) {
        final key = field.envKey.toUpperCase();
        if (!key.contains('PORT')) continue;
        if (key.contains('HTTPS') && plan.targetHttpsPort != null) {
          params[field.envKey] = plan.targetHttpsPort;
        } else if (!key.contains('HTTPS') && plan.targetHttpPort != null) {
          params[field.envKey] = plan.targetHttpPort;
        }
      }
    }
    return AppInstallReq(
      appDetailId: targetConfig.id,
      params: params,
      name: source.name,
      version: plan.targetVersion ?? source.version,
      taskID: taskId,
      advanced: sourceParams.advanced,
      cpuQuota: sourceParams.cpuQuota.round(),
      memoryLimit: sourceParams.memoryLimit.round(),
      memoryUnit: sourceParams.memoryUnit,
      containerName: sourceParams.containerName,
      allowPort: sourceParams.allowPort,
      editCompose: sourceParams.editCompose,
      dockerCompose: sourceParams.dockerCompose.isNotEmpty
          ? sourceParams.dockerCompose
          : targetConfig.dockerCompose,
      appID: targetAppKey,
      appKey: targetAppKey,
      pullImage: true,
      gpuConfig: false,
      specifyIP: sourceParams.specifyIP ?? '',
      restartPolicy: sourceParams.restartPolicy,
      hostMode: sourceParams.hostMode,
      webUI: sourceParams.webUI,
      type: sourceParams.type,
    );
  }

  Future<void> _backupTargetApp(
    AppInstalledDto target,
    String runId,
  ) async {
    final taskId = _uuid.v4();
    await _targetBackupApi.backupApp(
      name: target.appKey.isNotEmpty ? target.appKey : target.name,
      detailName: target.name,
      secret: '',
      taskID: taskId,
      description: 'OneDash pre-migration backup $runId',
    );
    await _targetWaiter.waitFor(
      taskId,
      subject: 'Backup conflicting target app ${target.name}',
    );
  }

  Future<void> _backupTargetDatabases(
    MigrationAppPlan plan,
    String runId, {
    void Function(MigrationProgress progress)? onProgress,
  }) async {
    final dbApp = plan.targetDatabaseApp;
    if (dbApp == null) {
      throw const AppMigrationException(
        'The target database service is not available for backup.',
      );
    }
    final conflictingDatabases = plan.issues
        .where((issue) => issue.code == 'target_database_conflict')
        .map((issue) => issue.subject)
        .where((name) => name.isNotEmpty)
        .toSet();
    for (final database in conflictingDatabases) {
      onProgress?.call(
        MigrationProgress(
          stage: MigrationStage.backingUpTargetDatabase,
          detail: database,
        ),
      );
      final taskId = _uuid.v4();
      await _targetBackupApi.backupDatabase(
        type: dbApp.appKey.isNotEmpty ? dbApp.appKey : dbApp.name,
        name: dbApp.name,
        detailName: database,
        secret: '',
        taskID: taskId,
        description: 'OneDash migration target database backup $runId',
      );
      await _targetWaiter.waitFor(
        taskId,
        subject: 'Backup target database $database',
      );
    }
  }

  Future<List<AppInstalledDto>> _fetchInstalledApps(AppApi api) async {
    final result = <AppInstalledDto>[];
    var page = 1;
    while (true) {
      final current = await api.searchInstalledApps(
        AppInstalledSearchReq(page: page, pageSize: 100),
      );
      result.addAll(current.items);
      if (current.items.isEmpty || result.length >= current.total) break;
      page++;
    }
    return result;
  }

  Future<AppInstalledDto?> _findInstalledApp(String name) async {
    final apps = await _fetchInstalledApps(_targetAppApi);
    return apps.where((app) => app.name == name).firstOrNull;
  }

  Future<void> _uploadToTarget(
    File file,
    String targetDir,
    String fileName,
  ) async {
    final fileSize = await file.length();
    if (fileSize <= _maxSingleFileSize) {
      await _targetFileApi.uploadFiles(
        filePaths: [file.path],
        targetPath: targetDir,
        overwrite: true,
        options: Options(
          receiveTimeout: _transferTimeout,
          sendTimeout: _transferTimeout,
        ),
      );
      return;
    }
    final chunkCount = (fileSize / _chunkSize).ceil();
    final uploadId = _uuid.v4();
    try {
      for (var index = 0; index < chunkCount; index++) {
        final start = index * _chunkSize;
        final end = min(start + _chunkSize, fileSize);
        await _targetFileApi.uploadChunk(
          filePath: file.path,
          filename: fileName,
          targetPath: targetDir,
          chunkIndex: index,
          chunkCount: chunkCount,
          chunkStart: start,
          chunkEnd: end,
          uploadId: uploadId,
          fileSize: fileSize,
          overwrite: true,
          options: Options(
            receiveTimeout: _transferTimeout,
            sendTimeout: _transferTimeout,
          ),
        );
      }
    } catch (_) {
      try {
        await _targetFileApi.stopChunkUpload(uploadId);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _cleanup({
    required File localFile,
    required String targetFilePath,
    required String targetUploadDir,
  }) async {
    try {
      await _targetFileApi.deleteFile(
        path: targetFilePath,
        isDir: false,
        forceDelete: true,
      );
    } catch (_) {}
    try {
      await _targetFileApi.deleteFile(
        path: targetUploadDir,
        isDir: true,
        forceDelete: true,
      );
    } catch (_) {}
    try {
      if (await localFile.exists()) await localFile.delete();
    } catch (_) {}
  }

  static bool _isDatabaseServer(String key, String appType) {
    final normalizedKey = key.toLowerCase();
    final normalizedType = appType.toLowerCase();
    return normalizedType == 'database' ||
        normalizedKey == 'mysql' ||
        normalizedKey == 'mariadb' ||
        normalizedKey == 'postgresql' ||
        normalizedKey == 'mongodb' ||
        normalizedKey == 'redis';
  }

  static String _safeFileName(String value) {
    return value.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
  }
}
