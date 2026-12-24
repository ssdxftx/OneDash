import 'dart:io';

import 'package:uuid/uuid.dart';

import '../../core/network/dio_client.dart';
import '../../domain/entities/app_migration_plan.dart';
import '../../domain/entities/data_migration_plan.dart';
import '../api/app_api.dart';
import '../api/backup_api.dart';
import '../api/database_api.dart';
import '../api/task_waiter.dart';
import '../dto/app/app_install_config_dto.dart';
import '../dto/app/app_install_req.dart';
import '../dto/backup/backup_record_search_req.dart';
import '../dto/database/database_instance_dto.dart';
import 'migration_transfer.dart';

class DatabaseMigrationException implements Exception {
  const DatabaseMigrationException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Migrates standalone MySQL/MariaDB/PostgreSQL/MongoDB databases.
///
/// Redis is listed as blocked because 1Panel has no recover-by-upload branch
/// for Redis. Database cluster types are also listed as blocked until their
/// restore semantics are verified.
class DatabaseMigrationService {
  DatabaseMigrationService({
    required DioClient sourceClient,
    required DioClient targetClient,
    required Directory tempDir,
  }) : _sourceDatabaseApi = DatabaseApi(sourceClient),
       _targetDatabaseApi = DatabaseApi(targetClient),
       _targetAppApi = AppApi(targetClient),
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

  final DatabaseApi _sourceDatabaseApi;
  final DatabaseApi _targetDatabaseApi;
  final AppApi _targetAppApi;
  final BackupApi _sourceBackupApi;
  final BackupApi _targetBackupApi;
  final TaskWaiter _targetWaiter;
  final MigrationTransfer _transfer;

  static const _supportedTypes = {
    'mysql',
    'mariadb',
    'postgresql',
    'mongodb',
    'mysql-cluster',
    'postgresql-cluster',
  };
  static const _redisTypes = {'redis', 'redis-cluster'};
  static const _allTypes =
      'mysql,mariadb,postgresql,mongodb,mysql-cluster,postgresql-cluster,redis,redis-cluster';
  static const _systemDatabases = {
    'mysql',
    'information_schema',
    'performance_schema',
    'sys',
    'postgres',
    'template0',
    'template1',
    'admin',
    'local',
    'config',
  };

  Future<List<DatabaseMigrationPlan>> scan() async {
    final sourceInstances = await _fetchInstances(_sourceDatabaseApi);
    final targetInstances = await _fetchInstances(_targetDatabaseApi);
    final plans = <DatabaseMigrationPlan>[];

    for (final sourceInstance in sourceInstances) {
      final targetInstance = targetInstances
          .where(
            (target) =>
                target.type == sourceInstance.type &&
                target.database == sourceInstance.database,
          )
          .firstOrNull;

      if (!_supportedTypes.contains(sourceInstance.type)) {
        plans.add(
          DatabaseMigrationPlan(
            sourceInstance: sourceInstance,
            targetInstance: targetInstance,
            issues: [
              MigrationIssue(
                code: _redisTypes.contains(sourceInstance.type)
                    ? 'redis_upload_unsupported'
                    : 'database_type_unsupported',
                severity: MigrationSeverity.blocking,
                subject: sourceInstance.type,
              ),
              if (targetInstance == null)
                MigrationIssue(
                  code: 'target_database_instance_missing',
                  severity: MigrationSeverity.blocking,
                  subject: sourceInstance.database,
                ),
            ],
          ),
        );
        continue;
      }

      final sourceDatabases = await _fetchDatabases(
        _sourceDatabaseApi,
        sourceInstance,
      );
      final targetDatabases = targetInstance == null
          ? const <DatabaseSearchItemDto>[]
          : await _fetchDatabases(_targetDatabaseApi, targetInstance);

      for (final sourceDatabase in sourceDatabases) {
        if (_systemDatabases.contains(sourceDatabase.name.toLowerCase())) {
          continue;
        }
        final targetDatabase = targetDatabases
            .where((database) => database.name == sourceDatabase.name)
            .firstOrNull;
        final issues = <MigrationIssue>[
          if (targetInstance == null)
            MigrationIssue(
              code: 'target_database_instance_missing',
              severity: MigrationSeverity.blocking,
              subject: sourceInstance.database,
            )
          else if (targetDatabase == null)
            MigrationIssue(
              code: 'target_database_missing',
              severity: MigrationSeverity.blocking,
              subject: sourceDatabase.name,
            )
          else
            MigrationIssue(
              code: 'target_database_conflict',
              severity: MigrationSeverity.blocking,
              subject: sourceDatabase.name,
            ),
          if (targetInstance != null &&
              targetDatabase == null &&
              (sourceDatabase.username.isEmpty ||
                  sourceDatabase.password.isEmpty))
            MigrationIssue(
              code: 'target_database_credentials_generated',
              severity: MigrationSeverity.warning,
              subject: sourceDatabase.name,
            ),
        ];
        plans.add(
          DatabaseMigrationPlan(
            sourceInstance: sourceInstance,
            sourceDatabase: sourceDatabase,
            targetInstance: targetInstance,
            targetDatabase: targetDatabase,
            issues: issues,
          ),
        );
      }
    }

    plans.sort((a, b) {
      final type = a.sourceInstance.type.compareTo(b.sourceInstance.type);
      if (type != 0) return type;
      final instance = a.sourceInstance.database.compareTo(
        b.sourceInstance.database,
      );
      if (instance != 0) return instance;
      return a.sourceName.compareTo(b.sourceName);
    });
    return plans;
  }

  Future<DatabaseMigrationResult> migrate(
    DatabaseMigrationPlan plan, {
    DatabaseMigrationOptions options = const DatabaseMigrationOptions(),
    void Function(MigrationProgress progress)? onProgress,
  }) async {
    if (!plan.canRunWith(options)) {
      throw const DatabaseMigrationException(
        'The database migration plan is blocked.',
      );
    }
    final source = plan.sourceDatabase;
    if (source == null) {
      throw const DatabaseMigrationException(
        'The database migration plan is incomplete.',
      );
    }
    var targetInstance = plan.targetInstance;
    if (targetInstance == null) {
      if (!options.allowCreateTargetInstance) {
        throw const DatabaseMigrationException(
          'The target database instance is missing.',
        );
      }
      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.installingTargetDatabase),
      );
      targetInstance = await _installTargetInstance(plan.sourceInstance);
    }
    if (plan.targetDatabase == null && !options.allowCreateTargetDatabase) {
      throw const DatabaseMigrationException('The target database is missing.');
    }

    final type = plan.sourceInstance.type;
    if (!_supportedTypes.contains(type)) {
      throw DatabaseMigrationException(
        'Database type $type cannot be migrated.',
      );
    }

    final runId = const Uuid().v4();
    final backupTaskId = const Uuid().v4();
    final recoverTaskId = const Uuid().v4();
    File? localFile;
    String? targetUploadDir;
    String? targetFilePath;

    try {
      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.backingUp),
      );
      await _sourceBackupApi.backupDatabase(
        type: type,
        name: source.name,
        detailName: plan.sourceInstance.database,
        secret: '',
        taskID: backupTaskId,
        description: 'OneDash migration backup of ${source.name}',
      );
      final record = await _transfer.waitForBackupRecord(
        type: type,
        name: source.name,
        detailName: plan.sourceInstance.database,
        taskID: backupTaskId,
        subject: 'Backup database ${source.name}',
      );

      final existingTarget = plan.targetDatabase;
      var createdTarget = false;
      if (existingTarget != null) {
        onProgress?.call(
          const MigrationProgress(
            stage: MigrationStage.backingUpTargetDatabase,
          ),
        );
        await _backupTargetDatabase(
          targetInstance: targetInstance,
          databaseName: existingTarget.name,
        );
      } else {
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.creatingTargetDatabase),
        );
        await _createTargetDatabase(
          source: source,
          sourceType: type,
          targetInstance: targetInstance,
        );
        createdTarget = true;
        final target = await _waitForTargetDatabase(
          targetInstance: targetInstance,
          databaseName: source.name,
        );
        if (target == null) {
          throw DatabaseMigrationException(
            'Target database ${source.name} was not created.',
          );
        }
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.downloading),
      );
      final fileName = MigrationTransfer.safeFileName(record.fileName);
      localFile = await _transfer.localFile(fileName);
      await _transfer.downloadRecord(record: record, localFile: localFile);

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.uploading),
      );
      targetUploadDir = await _transfer.targetUploadDir(runId);
      targetFilePath = '$targetUploadDir/$fileName';
      await _transfer.uploadFile(
        file: localFile,
        targetDir: targetUploadDir,
        fileName: fileName,
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.recovering),
      );
      await _targetBackupApi.recoverByUpload(
        downloadAccountID: 1,
        type: type,
        name: source.name,
        detailName: targetInstance.database,
        file: targetFilePath,
        secret: '',
        taskID: recoverTaskId,
        timeout: 1800,
      );
      await _targetWaiter.waitFor(
        recoverTaskId,
        subject: 'Recover database ${source.name}',
      );

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.verifying),
      );
      final target = await _waitForTargetDatabase(
        targetInstance: targetInstance,
        databaseName: source.name,
      );
      if (target == null) {
        throw DatabaseMigrationException(
          'Target database ${source.name} was not found after recovery.',
        );
      }

      onProgress?.call(const MigrationProgress(stage: MigrationStage.cleaning));
      await _transfer.cleanup(
        localFile: localFile,
        targetFilePath: targetFilePath,
        targetUploadDir: targetUploadDir,
      );
      onProgress?.call(const MigrationProgress(stage: MigrationStage.done));
      return DatabaseMigrationResult(
        targetDatabaseId: target.id,
        recordFileName: record.fileName,
        createdTargetDatabase: createdTarget,
      );
    } finally {
      try {
        if (localFile != null && await localFile.exists()) {
          await localFile.delete();
        }
      } catch (_) {}
    }
  }

  Future<List<DatabaseInstanceDto>> _fetchInstances(DatabaseApi api) async {
    final instances = await api.listInstances(_allTypes);
    return instances
        .where((instance) => instance.database.isNotEmpty)
        .toList(growable: false);
  }

  Future<List<DatabaseSearchItemDto>> _fetchDatabases(
    DatabaseApi api,
    DatabaseInstanceDto instance,
  ) async {
    final result = <DatabaseSearchItemDto>[];
    var page = 1;
    while (true) {
      final current = switch (instance.type) {
        'mysql' || 'mariadb' || 'mysql-cluster' => await api.searchDatabases(
          database: instance.database,
          page: page,
          pageSize: 100,
        ),
        'postgresql' || 'postgresql-cluster' => await api.searchPgDatabases(
          database: instance.database,
          page: page,
          pageSize: 100,
        ),
        'mongodb' => await api.searchMongoDatabases(
          database: instance.database,
          page: page,
          pageSize: 100,
        ),
        _ => throw DatabaseMigrationException(
          'Database type ${instance.type} is not supported.',
        ),
      };
      result.addAll(current.items.map((item) => item.withType(instance.type)));
      if (current.items.isEmpty || result.length >= current.total) break;
      page++;
    }
    return result;
  }

  Future<void> _backupTargetDatabase({
    required DatabaseInstanceDto targetInstance,
    required String databaseName,
  }) async {
    final taskId = const Uuid().v4();
    await _targetBackupApi.backupDatabase(
      type: targetInstance.type,
      name: databaseName,
      detailName: targetInstance.database,
      secret: '',
      taskID: taskId,
      description: 'OneDash pre-migration backup of $databaseName',
    );
    await _waitForTargetBackupRecord(
      type: targetInstance.type,
      name: databaseName,
      detailName: targetInstance.database,
      taskId: taskId,
    );
  }

  Future<void> _waitForTargetBackupRecord({
    required String type,
    required String name,
    required String detailName,
    required String taskId,
  }) async {
    for (var attempt = 0; attempt < 300; attempt++) {
      final page = await _targetBackupApi.searchRecords(
        BackupRecordSearchReq(
          page: 1,
          pageSize: 50,
          type: type,
          name: name,
          detailName: detailName,
        ),
      );
      final record = page.items
          .where((item) => item.taskID == taskId)
          .firstOrNull;
      if (record != null) {
        final status = record.status.toLowerCase();
        if (status == 'success') return;
        if (status == 'failed' || status == 'error') {
          throw DatabaseMigrationException(
            'Target database backup $name failed: ${record.message}',
          );
        }
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw DatabaseMigrationException('Target database backup $name timed out.');
  }

  Future<void> _createTargetDatabase({
    required DatabaseSearchItemDto source,
    required String sourceType,
    required DatabaseInstanceDto targetInstance,
  }) async {
    final username = source.username.isNotEmpty && source.password.isNotEmpty
        ? source.username
        : _generatedUsername(source.name);
    final password = source.password.isNotEmpty
        ? source.password
        : const Uuid().v4().replaceAll('-', '').substring(0, 16);
    final body = <String, dynamic>{
      'name': source.name,
      'from': targetInstance.from,
      'database': targetInstance.database,
      'username': username,
      'password': password,
      'description': '',
    };
    switch (sourceType) {
      case 'mysql':
      case 'mariadb':
      case 'mysql-cluster':
        body['format'] = source.format.isEmpty ? 'utf8mb4' : source.format;
        body['collation'] = source.collation;
        body['permission'] = source.permission.isEmpty
            ? '%'
            : source.permission;
        await _targetDatabaseApi.createDatabase(body);
      case 'postgresql':
      case 'postgresql-cluster':
        body['format'] = 'UTF8';
        body['superUser'] = source.superUser ?? false;
        await _targetDatabaseApi.createPgDatabase(body);
      case 'mongodb':
        body['permission'] = source.permission.isEmpty
            ? 'readWrite'
            : source.permission;
        await _targetDatabaseApi.createMongoDatabase(body);
      default:
        throw DatabaseMigrationException(
          'Database type $sourceType cannot be created.',
        );
    }
  }

  Future<DatabaseInstanceDto> _installTargetInstance(
    DatabaseInstanceDto sourceInstance,
  ) async {
    final detail = await _targetAppApi.getAppDetail(sourceInstance.type);
    if (detail.versions.isEmpty) {
      throw DatabaseMigrationException(
        'No installable version is available for ${sourceInstance.type}.',
      );
    }
    final version = detail.versions.contains(sourceInstance.version)
        ? sourceInstance.version
        : detail.versions.first;
    final config = await _targetAppApi.getAppInstallConfig(detail.id, version);
    final taskId = const Uuid().v4();
    await _targetAppApi.installApp(
      AppInstallReq(
        appDetailId: detail.id,
        params: _defaultInstallParams(config, sourceInstance),
        name: sourceInstance.database,
        version: version,
        taskID: taskId,
        advanced: true,
        appID: detail.key,
        appKey: detail.key,
        type: detail.type,
      ),
    );
    await _targetWaiter.waitFor(
      taskId,
      subject: 'Install target database instance ${sourceInstance.database}',
    );
    for (var attempt = 0; attempt < 60; attempt++) {
      final instances = await _fetchInstances(_targetDatabaseApi);
      final match = instances
          .where(
            (instance) =>
                instance.type == sourceInstance.type &&
                instance.database == sourceInstance.database,
          )
          .firstOrNull;
      if (match != null) return match;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw DatabaseMigrationException(
      'Target database instance ${sourceInstance.database} was not created.',
    );
  }

  Map<String, dynamic> _defaultInstallParams(
    AppInstallConfigDto config,
    DatabaseInstanceDto sourceInstance,
  ) {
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
        params[key] = const Uuid().v4().replaceAll('-', '');
      } else if (key.toUpperCase().contains('PORT')) {
        params[key] = sourceInstance.port > 0
            ? sourceInstance.port
            : _defaultPort(sourceInstance.type);
      }
    }
    return params;
  }

  int _defaultPort(String type) {
    return switch (type) {
      'mysql' || 'mariadb' || 'mysql-cluster' => 3306,
      'postgresql' || 'postgresql-cluster' => 5432,
      'mongodb' => 27017,
      _ => 0,
    };
  }

  String _generatedUsername(String databaseName) {
    final sanitized = databaseName.replaceAll(RegExp(r'[^A-Za-z0-9_]'), '_');
    final suffix = sanitized.isEmpty ? 'database' : sanitized;
    final value = 'onedash_$suffix';
    return value.length <= 32 ? value : value.substring(0, 32);
  }

  Future<DatabaseSearchItemDto?> _waitForTargetDatabase({
    required DatabaseInstanceDto targetInstance,
    required String databaseName,
  }) async {
    for (var attempt = 0; attempt < 20; attempt++) {
      final databases = await _fetchDatabases(
        _targetDatabaseApi,
        targetInstance,
      );
      final match = databases
          .where((database) => database.name == databaseName)
          .firstOrNull;
      if (match != null) return match;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
  }
}
