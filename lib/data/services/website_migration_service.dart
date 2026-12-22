import 'dart:io';

import 'package:uuid/uuid.dart';

import '../../core/network/dio_client.dart';
import '../../domain/entities/app_migration_plan.dart';
import '../../domain/entities/data_migration_plan.dart';
import '../api/app_api.dart';
import '../api/backup_api.dart';
import '../api/database_api.dart';
import '../api/group_api.dart';
import '../api/runtime_api.dart';
import '../api/task_waiter.dart';
import '../api/website_api.dart';
import '../dto/app/app_installed_dto.dart';
import '../dto/app/app_installed_search_req.dart';
import '../dto/backup/backup_record_dto.dart';
import '../dto/database/database_instance_dto.dart';
import '../dto/runtime/runtime_dto.dart';
import '../dto/website/website_create_req.dart';
import '../dto/website/website_detail_dto.dart';
import '../dto/website/website_domain_req.dart';
import '../dto/website/website_dto.dart';
import '../dto/website/website_group_dto.dart';
import '../dto/website/website_search_req.dart';
import 'migration_archive.dart';
import 'migration_transfer.dart';

class WebsiteMigrationException implements Exception {
  const WebsiteMigrationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class WebsiteMigrationService {
  WebsiteMigrationService({
    required DioClient sourceClient,
    required DioClient targetClient,
    required Directory tempDir,
  }) : _sourceWebsiteApi = WebsiteApi(sourceClient),
       _targetWebsiteApi = WebsiteApi(targetClient),
       _sourceGroupApi = GroupApi(sourceClient),
       _targetGroupApi = GroupApi(targetClient),
       _targetAppApi = AppApi(targetClient),
       _targetRuntimeApi = RuntimeApi(targetClient),
       _sourceBackupApi = BackupApi(sourceClient),
       _targetBackupApi = BackupApi(targetClient),
       _sourceDatabaseApi = DatabaseApi(sourceClient),
       _targetDatabaseApi = DatabaseApi(targetClient),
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

  final WebsiteApi _sourceWebsiteApi;
  final WebsiteApi _targetWebsiteApi;
  final GroupApi _sourceGroupApi;
  final GroupApi _targetGroupApi;
  final AppApi _targetAppApi;
  final RuntimeApi _targetRuntimeApi;
  final BackupApi _sourceBackupApi;
  final BackupApi _targetBackupApi;
  final DatabaseApi _sourceDatabaseApi;
  final DatabaseApi _targetDatabaseApi;
  final TaskWaiter _targetWaiter;
  final MigrationTransfer _transfer;

  static const _uuid = Uuid();

  Future<List<WebsiteMigrationPlan>> scan() async {
    final sourceWebsites = await _fetchWebsites(_sourceWebsiteApi);
    final targetWebsites = await _fetchWebsites(_targetWebsiteApi);
    final sourceGroups = await _sourceGroupApi.searchGroups(type: 'website');
    final targetGroups = await _targetGroupApi.searchGroups(type: 'website');
    final targetApps = await _fetchInstalledApps(_targetAppApi);
    final targetRuntimes = await _fetchRuntimes(_targetRuntimeApi);
    final plans = <WebsiteMigrationPlan>[];
    for (final source in sourceWebsites) {
      plans.add(
        await _planWebsite(
          source,
          targetWebsites,
          sourceGroups,
          targetGroups,
          targetApps,
          targetRuntimes,
        ),
      );
    }
    plans.sort((a, b) => _alias(a.source).compareTo(_alias(b.source)));
    return plans;
  }

  Future<WebsiteMigrationResult> migrate(
    WebsiteMigrationPlan plan, {
    WebsiteMigrationOptions options = const WebsiteMigrationOptions(),
    void Function(MigrationProgress progress)? onProgress,
  }) async {
    if (!plan.canRunWith(options)) {
      throw const WebsiteMigrationException(
        'The migration plan has blocking issues.',
      );
    }
    final source = plan.source;
    final alias = _alias(source);
    if (plan.targetWebsite != null && !options.allowNameConflict) {
      throw WebsiteMigrationException(
        'Target already has a website named $alias.',
      );
    }
    final runId = _uuid.v4();
    final backupTaskId = _uuid.v4();
    final recoverTaskId = _uuid.v4();
    final createTaskId = _uuid.v4();
    final targetUploadDir = await _transfer.targetUploadDir(runId);
    final recordFileName =
        '$runId-${MigrationTransfer.safeFileName(alias)}.tar.gz';
    final localFile = await _transfer.localFile(recordFileName);

    try {
      final stopSource =
          options.stopSourceForBackup &&
          source.status.toLowerCase() == 'running';
      if (stopSource) {
        await _sourceWebsiteApi.operateWebsite(source.id, 'stop');
      }
      BackupRecordDto record;
      try {
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.backingUp),
        );
        await _sourceBackupApi.backupWebsite(
          name: alias,
          detailName: alias,
          secret: '',
          taskID: backupTaskId,
          description: 'OneDash migration $runId',
        );
        record = await _transfer.waitForBackupRecord(
          type: 'website',
          name: alias,
          detailName: alias,
          taskID: backupTaskId,
          subject: 'Backup website $alias',
        );
      } finally {
        if (stopSource) {
          await _sourceWebsiteApi.operateWebsite(source.id, 'start');
        }
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.downloading),
      );
      await _transfer.downloadRecord(record: record, localFile: localFile);
      final disableSsl =
          options.allowSslDowngrade &&
          plan.issues.any((issue) => issue.code == 'website_ssl_unsupported');
      await MigrationArchive.rewriteWebsite(
        file: localFile,
        appInstallId: plan.targetAppInstallId ?? 0,
        runtimeId: plan.targetRuntimeId ?? 0,
        disableSsl: disableSsl,
        databaseId: plan.targetDatabaseId ?? 0,
      );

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
      if (plan.targetWebsite != null && options.allowNameConflict) {
        await _deleteTargetWebsite(plan.targetWebsite!);
      }
      final targetWebsiteId = await _ensureTargetWebsite(
        plan,
        alias,
        createTaskId,
      );
      await _targetBackupApi.recoverByUpload(
        downloadAccountID: 1,
        type: 'website',
        name: alias,
        detailName: alias,
        file: '$targetUploadDir/$recordFileName',
        secret: '',
        taskID: recoverTaskId,
        timeout: 1800,
      );
      await _targetWaiter.waitFor(
        recoverTaskId,
        subject: 'Recover website $alias',
      );
      if (disableSsl) {
        await _targetWebsiteApi.updateWebsiteHttps(targetWebsiteId, {
          'websiteId': targetWebsiteId,
          'enable': false,
          'websiteSSLId': 0,
          'type': 'existed',
          'importType': 'paste',
          'privateKey': '',
          'certificate': '',
          'privateKeyPath': '',
          'certificatePath': '',
          'httpConfig': 'HTTPAlso',
          'SSLProtocol': ['TLSv1.3', 'TLSv1.2'],
          'algorithm': '',
          'hsts': false,
          'hstsIncludeSubDomains': false,
          'http3': false,
          'httpsPorts': [443],
        });
      }

      onProgress?.call(
        const MigrationProgress(stage: MigrationStage.verifying),
      );
      final target = await _findTargetWebsite(alias);
      if (target == null) {
        throw WebsiteMigrationException(
          'Target website $alias was not found after recovery.',
        );
      }
      if (target.type.toLowerCase() != source.type.toLowerCase()) {
        throw WebsiteMigrationException(
          'Target website $alias has type ${target.type}, expected ${source.type}.',
        );
      }
      if (target.id != targetWebsiteId) {
        throw WebsiteMigrationException(
          'Target website $alias changed identity during recovery.',
        );
      }

      onProgress?.call(const MigrationProgress(stage: MigrationStage.cleaning));
      await _transfer.cleanup(
        localFile: localFile,
        targetFilePath: '$targetUploadDir/$recordFileName',
        targetUploadDir: targetUploadDir,
      );
      onProgress?.call(const MigrationProgress(stage: MigrationStage.done));
      return WebsiteMigrationResult(
        targetWebsiteId: target.id,
        recordFileName: record.fileName,
      );
    } finally {
      try {
        if (await localFile.exists()) await localFile.delete();
      } catch (_) {}
    }
  }

  Future<WebsiteMigrationPlan> _planWebsite(
    WebsiteDto source,
    List<WebsiteDto> targetWebsites,
    List<WebsiteGroupDto> sourceGroups,
    List<WebsiteGroupDto> targetGroups,
    List<AppInstalledDto> targetApps,
    List<RuntimeDto> targetRuntimes,
  ) async {
    final issues = <MigrationIssue>[];
    final alias = _alias(source);
    if (alias.isEmpty) {
      issues.add(
        const MigrationIssue(
          code: 'source_alias_missing',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    WebsiteDetailDto? detail;
    try {
      detail = await _sourceWebsiteApi.getWebsite(source.id);
    } catch (_) {
      issues.add(
        const MigrationIssue(
          code: 'source_detail_unavailable',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    final targetWebsite = targetWebsites
        .where((website) => _alias(website) == alias)
        .firstOrNull;
    if (targetWebsite != null) {
      issues.add(
        MigrationIssue(
          code: 'target_name_conflict',
          severity: MigrationSeverity.blocking,
          subject: alias,
        ),
      );
    }

    final type = source.type.toLowerCase();
    if (!const {'static', 'deployment', 'runtime'}.contains(type)) {
      issues.add(
        MigrationIssue(
          code: 'website_type_unsupported',
          severity: MigrationSeverity.blocking,
          subject: source.type,
        ),
      );
    }

    int? targetAppInstallId;
    if (type == 'deployment') {
      final appName = source.appName.isNotEmpty
          ? source.appName
          : (detail?.website.appName ?? '');
      if (appName.isEmpty) {
        issues.add(
          const MigrationIssue(
            code: 'source_app_unknown',
            severity: MigrationSeverity.blocking,
          ),
        );
      } else {
        final targetApp = targetApps
            .where((app) => app.name == appName)
            .firstOrNull;
        if (targetApp == null) {
          issues.add(
            MigrationIssue(
              code: 'target_app_missing',
              severity: MigrationSeverity.blocking,
              subject: appName,
            ),
          );
        } else {
          targetAppInstallId = targetApp.id;
        }
      }
    }

    int? targetRuntimeId;
    if (type == 'runtime') {
      final runtimeName = source.runtimeName;
      if (runtimeName.isEmpty) {
        issues.add(
          const MigrationIssue(
            code: 'source_runtime_unknown',
            severity: MigrationSeverity.blocking,
          ),
        );
      } else {
        final targetRuntime = targetRuntimes
            .where((runtime) => runtime.name == runtimeName)
            .firstOrNull;
        if (targetRuntime == null) {
          issues.add(
            MigrationIssue(
              code: 'target_runtime_missing',
              severity: MigrationSeverity.blocking,
              subject: runtimeName,
            ),
          );
        } else {
          targetRuntimeId = targetRuntime.id;
        }
      }
    }

    final dbID = detail?.website.dbID ?? source.dbID;
    final dbType = detail?.website.dbType ?? source.dbType;
    int? targetDatabaseId;
    if (dbID > 0) {
      DatabaseSearchItemDto? sourceDatabase;
      try {
        sourceDatabase = await _findSourceDatabase(dbID, dbType);
      } catch (_) {
        sourceDatabase = null;
      }
      if (sourceDatabase == null) {
        issues.add(
          MigrationIssue(
            code: 'website_database_unsupported',
            severity: MigrationSeverity.blocking,
            subject: dbType,
          ),
        );
      } else {
        DatabaseSearchItemDto? targetDatabase;
        try {
          targetDatabase = await _findTargetDatabase(
            sourceDatabase.name,
            dbType,
          );
        } catch (_) {
          targetDatabase = null;
        }
        if (targetDatabase == null) {
          issues.add(
            MigrationIssue(
              code: 'target_database_record_missing',
              severity: MigrationSeverity.blocking,
              subject: sourceDatabase.name,
            ),
          );
        } else {
          targetDatabaseId = targetDatabase.id;
        }
      }
    }
    final sslId = detail?.webSiteSSLId ?? 0;
    final hasSslDomain = detail?.domains.any((domain) => domain.ssl) ?? false;
    if (sslId > 0 || hasSslDomain || source.protocol.toLowerCase() == 'https') {
      issues.add(
        const MigrationIssue(
          code: 'website_ssl_unsupported',
          severity: MigrationSeverity.blocking,
        ),
      );
    }

    final sourceGroupId = detail?.webSiteGroupId ?? source.webSiteGroupId;
    final sourceGroup = sourceGroups
        .where((group) => group.id == sourceGroupId)
        .firstOrNull;
    final targetGroup =
        targetGroups
            .where((group) => group.name == sourceGroup?.name)
            .firstOrNull ??
        targetGroups.where((group) => group.isDefault).firstOrNull ??
        targetGroups.firstOrNull;
    if (targetGroup == null) {
      issues.add(
        const MigrationIssue(
          code: 'target_group_missing',
          severity: MigrationSeverity.blocking,
        ),
      );
    }

    final domains = <WebsiteDomainReq>[];
    for (final domain in detail?.domains ?? const <WebsiteDomainDto>[]) {
      if (domain.domain.isEmpty) continue;
      domains.add(
        WebsiteDomainReq(
          domain: domain.domain,
          port: domain.port <= 0 ? 80 : domain.port,
          ssl: false,
        ),
      );
    }
    if (domains.isEmpty && source.primaryDomain.isNotEmpty) {
      domains.add(
        WebsiteDomainReq(domain: source.primaryDomain, port: 80, ssl: false),
      );
    }

    return WebsiteMigrationPlan(
      source: source,
      targetWebsite: targetWebsite,
      sourceDetail: detail,
      targetAppInstallId: targetAppInstallId,
      targetRuntimeId: targetRuntimeId,
      targetDatabaseId: targetDatabaseId,
      targetGroupId: targetGroup?.id,
      domains: domains,
      issues: issues,
    );
  }

  Future<int> _ensureTargetWebsite(
    WebsiteMigrationPlan plan,
    String alias,
    String taskID,
  ) async {
    final existing = await _findTargetWebsite(alias);
    if (existing != null) return existing.id;
    final groupId = plan.targetGroupId;
    if (groupId == null || groupId <= 0) {
      throw const WebsiteMigrationException(
        'The target website group is unavailable.',
      );
    }
    await _targetWebsiteApi.createWebsite(
      WebsiteCreateReq(
        alias: alias,
        type: plan.source.type,
        domains: plan.domains,
        webSiteGroupID: groupId,
        remark: plan.source.remark,
        appType: 'installed',
        appInstallID: plan.targetAppInstallId ?? 0,
        runtimeID: plan.targetRuntimeId ?? 0,
        siteDir: plan.source.siteDir,
        taskID: taskID,
        ipv6: plan.source.ipv6,
        name: alias,
      ),
    );
    final created = await _findTargetWebsite(alias, attempts: 20);
    if (created == null) {
      throw WebsiteMigrationException(
        'Target website $alias was not found after creation.',
      );
    }
    return created.id;
  }

  Future<void> _deleteTargetWebsite(WebsiteDto target) async {
    await _targetWebsiteApi.deleteWebsite(target.id, forceDelete: true);
    for (var attempt = 0; attempt < 20; attempt++) {
      if (await _findTargetWebsite(_alias(target)) == null) return;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    throw WebsiteMigrationException(
      'Target website ${_alias(target)} could not be removed.',
    );
  }

  Future<WebsiteDto?> _findTargetWebsite(
    String alias, {
    int attempts = 1,
  }) async {
    for (var attempt = 0; attempt < attempts; attempt++) {
      final page = await _targetWebsiteApi.searchWebsites(
        WebsiteSearchReq(name: alias, page: 1, pageSize: 50),
      );
      final match = page.items
          .where((website) => _alias(website) == alias)
          .firstOrNull;
      if (match != null) return match;
      if (attempt + 1 < attempts) {
        await Future<void>.delayed(const Duration(milliseconds: 500));
      }
    }
    return null;
  }

  Future<List<WebsiteDto>> _fetchWebsites(WebsiteApi api) async {
    final result = <WebsiteDto>[];
    var page = 1;
    while (true) {
      final current = await api.searchWebsites(
        WebsiteSearchReq(page: page, pageSize: 100),
      );
      result.addAll(current.items);
      if (current.items.isEmpty || result.length >= current.total) break;
      page++;
    }
    return result;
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

  Future<List<RuntimeDto>> _fetchRuntimes(RuntimeApi api) async {
    final result = <RuntimeDto>[];
    var page = 1;
    while (true) {
      final current = await api.searchRuntimes({'page': page, 'pageSize': 100});
      result.addAll(current.items);
      if (current.items.isEmpty || result.length >= current.total) break;
      page++;
    }
    return result;
  }

  Future<DatabaseSearchItemDto?> _findSourceDatabase(
    int databaseId,
    String databaseType,
  ) {
    return _findDatabase(
      _sourceDatabaseApi,
      databaseType: databaseType,
      databaseId: databaseId,
    );
  }

  Future<DatabaseSearchItemDto?> _findTargetDatabase(
    String name,
    String databaseType,
  ) {
    return _findDatabase(
      _targetDatabaseApi,
      databaseType: databaseType,
      databaseName: name,
    );
  }

  Future<DatabaseSearchItemDto?> _findDatabase(
    DatabaseApi api, {
    required String databaseType,
    int? databaseId,
    String? databaseName,
  }) async {
    final type = databaseType.toLowerCase();
    final isPostgres = type == 'postgresql' || type == 'postgresql-cluster';
    final instanceTypes = isPostgres
        ? 'postgresql,postgresql-cluster'
        : 'mysql,mariadb';
    final instances = await api.listInstances(instanceTypes);
    for (final instance in instances) {
      var page = 1;
      while (true) {
        final current = isPostgres
            ? await api.searchPgDatabases(
                database: instance.name,
                page: page,
                pageSize: 200,
              )
            : await api.searchDatabases(
                database: instance.name,
                page: page,
                pageSize: 200,
              );
        for (final item in current.items) {
          if (databaseId != null && item.id == databaseId) return item;
          if (databaseName != null && item.name == databaseName) return item;
        }
        if (current.items.length < 200 || page * 200 >= current.total) {
          break;
        }
        page++;
      }
    }
    return null;
  }

  static String _alias(WebsiteDto website) {
    return website.alias.isNotEmpty ? website.alias : website.primaryDomain;
  }
}
