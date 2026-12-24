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
import '../dto/app/app_install_config_dto.dart';
import '../dto/app/app_install_req.dart';
import '../dto/app/app_installed_dto.dart';
import '../dto/app/app_installed_info_dto.dart';
import '../dto/app/app_installed_search_req.dart';
import '../dto/backup/backup_record_dto.dart';
import '../dto/backup/backup_record_search_req.dart';
import '../dto/database/database_instance_dto.dart';
import '../dto/runtime/runtime_dto.dart';
import '../dto/website/website_create_req.dart';
import '../dto/website/website_detail_dto.dart';
import '../dto/website/website_domain_req.dart';
import '../dto/website/ssl_manage_dtos.dart';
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
       _sourceAppApi = AppApi(sourceClient),
       _targetAppApi = AppApi(targetClient),
       _sourceRuntimeApi = RuntimeApi(sourceClient),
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
  final AppApi _sourceAppApi;
  final AppApi _targetAppApi;
  final RuntimeApi _sourceRuntimeApi;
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
          sourceWebsites,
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
    var targetAppInstallId = plan.targetAppInstallId;
    var targetRuntimeId = plan.targetRuntimeId;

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
      if (plan.issues.any((issue) => issue.code == 'target_database_conflict')) {
        if (!options.allowDatabaseOverwrite) {
          throw const WebsiteMigrationException(
            'The target database already exists; overwrite was not allowed.',
          );
        }
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.backingUpTargetDatabase),
        );
        await _backupTargetDatabase(plan);
      }
      final type = source.type.toLowerCase();
      if (type == 'deployment' &&
          targetAppInstallId == null &&
          options.allowCreateTargetDependencies) {
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.installingTarget),
        );
        targetAppInstallId = await _installTargetApp(plan);
      }
      if (type == 'runtime' &&
          targetRuntimeId == null &&
          options.allowCreateTargetDependencies) {
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.installingTarget),
        );
        targetRuntimeId = await _installTargetRuntime(plan);
      }
      final disableSsl =
          options.allowSslDowngrade &&
          plan.issues.any((issue) => issue.code == 'website_ssl_unsupported');
      final sourceSslId = plan.sourceDetail?.webSiteSSLId ?? 0;
      var targetSslId = plan.targetSslId;
      if (!disableSsl && sourceSslId > 0) {
        final sourceSsl = await _sourceWebsiteApi.getSsl(sourceSslId);
        if (targetSslId == null) {
          await _targetWebsiteApi.uploadSsl(
            type: 'paste',
            certificate: sourceSsl.pem,
            privateKey: sourceSsl.privateKey,
            description: sourceSsl.description,
          );
          final sslDomain = sourceSsl.primaryDomain.trim().isEmpty
              ? alias
              : sourceSsl.primaryDomain.trim();
          final uploaded = await _findTargetSsl(sslDomain);
          if (uploaded == null) {
            throw WebsiteMigrationException(
              'Target SSL certificate $sslDomain could not be found after upload.',
            );
          }
          targetSslId = uploaded.id;
        }
      }
      var targetDatabaseId = plan.targetDatabaseId;
      if (plan.sourceDatabase != null && targetDatabaseId == null) {
        // Installing a database-backed deployment app creates and links its
        // logical database. Re-read the target panel before creating another
        // record with the same name.
        targetDatabaseId = (await _findPlannedTargetDatabase(plan))?.id;
      }
      if (targetDatabaseId == null &&
          plan.sourceDatabase != null &&
          options.allowCreateTargetDatabase) {
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.creatingTargetDatabase),
        );
        targetDatabaseId = await _createTargetDatabase(plan);
      }
      if (plan.sourceDatabase != null && targetDatabaseId == null) {
        throw WebsiteMigrationException(
          'The target database ${plan.targetDatabaseName ?? plan.sourceDatabase!.name} '
          'was not found or created.',
        );
      }
      await MigrationArchive.rewriteWebsite(
        file: localFile,
        appInstallId: targetAppInstallId ?? 0,
        runtimeId: targetRuntimeId ?? 0,
        disableSsl: disableSsl,
        databaseId: targetDatabaseId ?? 0,
        webSiteGroupId: plan.targetGroupId ?? 0,
        parentWebsiteId: plan.targetParentWebsiteId ?? 0,
        websiteSslId: targetSslId ?? 0,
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
        onProgress?.call(
          const MigrationProgress(stage: MigrationStage.backingUpTargetDatabase),
        );
        await _backupTargetWebsite(plan.targetWebsite!);
        await _deleteTargetWebsite(plan.targetWebsite!);
      }
      final targetWebsiteId = await _ensureTargetWebsite(
        plan,
        alias,
        createTaskId,
        appInstallId: targetAppInstallId,
        runtimeId: targetRuntimeId,
      );
      if (!disableSsl && targetSslId != null) {
        await _enableWebsiteHttps(targetWebsiteId, targetSslId);
      }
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
      } else if (targetSslId != null) {
        await _enableWebsiteHttps(targetWebsiteId, targetSslId);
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
    List<WebsiteDto> sourceWebsites,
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
    if (!const {
      'static',
      'deployment',
      'runtime',
      'proxy',
      'stream',
      'subsite',
    }.contains(type)) {
      issues.add(
        MigrationIssue(
          code: 'website_type_unsupported',
          severity: MigrationSeverity.blocking,
          subject: source.type,
        ),
      );
    }

    int? targetParentWebsiteId;
    if (type == 'subsite') {
      final parentId =
          detail?.website.parentWebsiteId ?? source.parentWebsiteId;
      final sourceParent = sourceWebsites
          .where((website) => website.id == parentId)
          .firstOrNull;
      if (parentId <= 0 || sourceParent == null) {
        issues.add(
          const MigrationIssue(
            code: 'source_parent_website_missing',
            severity: MigrationSeverity.blocking,
          ),
        );
      } else {
        final parentAlias = _alias(sourceParent);
        final targetParent = targetWebsites
            .where((website) => _alias(website) == parentAlias)
            .firstOrNull;
        if (targetParent == null) {
          issues.add(
            MigrationIssue(
              code: 'target_parent_website_missing',
              severity: MigrationSeverity.blocking,
              subject: parentAlias,
            ),
          );
        } else {
          targetParentWebsiteId = targetParent.id;
        }
      }
    }

    if (type == 'proxy' &&
        (detail?.website.proxy ?? source.proxy).trim().isEmpty) {
      issues.add(
        const MigrationIssue(
          code: 'source_proxy_missing',
          severity: MigrationSeverity.blocking,
        ),
      );
    }
    if (type == 'stream') {
      if ((detail?.website.streamPorts ?? source.streamPorts).trim().isEmpty) {
        issues.add(
          const MigrationIssue(
            code: 'source_stream_ports_missing',
            severity: MigrationSeverity.blocking,
          ),
        );
      }
      if ((detail?.website.primaryDomain ?? source.primaryDomain)
          .trim()
          .isEmpty) {
        issues.add(
          const MigrationIssue(
            code: 'source_stream_name_missing',
            severity: MigrationSeverity.blocking,
          ),
        );
      }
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
    DatabaseSearchItemDto? sourceDatabase;
    String? targetDatabaseInstance;
    String? targetDatabaseType;
    String? targetDatabaseName;
    if (dbID > 0) {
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
        final targetInstance = await _findTargetDatabaseInstance(
          sourceDatabase.instanceName,
          dbType,
        );
        if (targetInstance == null) {
          issues.add(
            MigrationIssue(
              code: 'target_database_instance_missing',
              severity: MigrationSeverity.blocking,
              subject: dbType,
            ),
          );
        } else {
          targetDatabaseInstance = targetInstance.name;
          targetDatabaseType = dbType;
          targetDatabaseName = sourceDatabase.name;
          DatabaseSearchItemDto? targetDatabase;
          var targetDatabaseCheckFailed = false;
          try {
            targetDatabase = await _findTargetDatabase(
              sourceDatabase.name,
              dbType,
              instanceName: targetInstance.name,
            );
          } catch (_) {
            targetDatabaseCheckFailed = true;
          }
          if (targetDatabaseCheckFailed) {
            issues.add(
              MigrationIssue(
                code: 'target_database_check_failed',
                severity: MigrationSeverity.blocking,
                subject: sourceDatabase.name,
              ),
            );
          } else if (targetDatabase == null) {
            issues.add(
              MigrationIssue(
                code: 'target_database_record_missing',
                severity: MigrationSeverity.blocking,
                subject: sourceDatabase.name,
              ),
            );
          } else {
            targetDatabaseId = targetDatabase.id;
            issues.add(
              MigrationIssue(
                code: 'target_database_conflict',
                severity: MigrationSeverity.blocking,
                subject: sourceDatabase.name,
              ),
            );
          }
        }
      }
    }
    int? targetSslId;
    final sslId = detail?.webSiteSSLId ?? 0;
    final hasSslDomain = detail?.domains.any((domain) => domain.ssl) ?? false;
    final usesHttps = source.protocol.toLowerCase() == 'https';
    if (sslId > 0) {
      try {
        final sourceSsl = await _sourceWebsiteApi.getSsl(sslId);
        if (sourceSsl.pem.trim().isEmpty ||
            sourceSsl.privateKey.trim().isEmpty) {
          throw const WebsiteMigrationException(
            'The source SSL certificate has no private material.',
          );
        }
        final sslDomain = sourceSsl.primaryDomain.trim().isEmpty
            ? alias
            : sourceSsl.primaryDomain.trim();
        final targetSsl = await _findTargetSsl(sslDomain);
        targetSslId = targetSsl?.id;
      } catch (_) {
        issues.add(
          const MigrationIssue(
            code: 'website_ssl_unsupported',
            severity: MigrationSeverity.blocking,
          ),
        );
      }
    } else if (hasSslDomain || usesHttps) {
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
    if (type != 'stream') {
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
    }

    return WebsiteMigrationPlan(
      source: source,
      targetWebsite: targetWebsite,
      sourceDetail: detail,
      targetAppInstallId: targetAppInstallId,
      targetRuntimeId: targetRuntimeId,
      targetDatabaseId: targetDatabaseId,
      sourceDatabase: sourceDatabase,
      targetDatabaseInstance: targetDatabaseInstance,
      targetDatabaseType: targetDatabaseType,
      targetDatabaseName: targetDatabaseName,
      targetSslId: targetSslId,
      targetGroupId: targetGroup?.id,
      targetParentWebsiteId: targetParentWebsiteId,
      domains: domains,
      issues: issues,
    );
  }

  Future<int> _ensureTargetWebsite(
    WebsiteMigrationPlan plan,
    String alias,
    String taskID, {
    int? appInstallId,
    int? runtimeId,
  }) async {
    final existing = await _findTargetWebsite(alias);
    if (existing != null) return existing.id;
    final groupId = plan.targetGroupId;
    if (groupId == null || groupId <= 0) {
      throw const WebsiteMigrationException(
        'The target website group is unavailable.',
      );
    }
    final source = plan.sourceDetail?.website ?? plan.source;
    await _targetWebsiteApi.createWebsite(
      WebsiteCreateReq(
        alias: alias,
        type: source.type,
        domains: plan.domains,
        webSiteGroupID: groupId,
        remark: source.remark,
        appType: 'installed',
        appInstallID: appInstallId ?? plan.targetAppInstallId ?? 0,
        runtimeID: runtimeId ?? plan.targetRuntimeId ?? 0,
        siteDir: source.siteDir,
        taskID: taskID,
        ipv6: source.ipv6,
        name: source.type.toLowerCase() == 'stream'
            ? source.primaryDomain
            : alias,
        proxy: source.proxy,
        proxyType: source.proxyType,
        parentWebsiteID: plan.targetParentWebsiteId ?? 0,
        streamPorts: source.streamPorts,
        udp: source.udp,
        algorithm: source.algorithm,
        servers: source.servers
            .whereType<Map>()
            .map(Map<String, dynamic>.from)
            .toList(growable: false),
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

  Future<int> _installTargetApp(WebsiteMigrationPlan plan) async {
    final sourceAppId =
        plan.sourceDetail?.website.appInstallId ?? plan.source.appInstallId;
    if (sourceAppId <= 0) {
      throw const WebsiteMigrationException(
        'The source deployment app could not be resolved.',
      );
    }
    final sourceInfo = await _sourceAppApi.getInstalledInfo(sourceAppId);
    final sourceParams = await _sourceAppApi.getInstalledParams(sourceAppId);
    final appKey = sourceInfo.appKey.isNotEmpty
        ? sourceInfo.appKey
        : plan.source.appName;
    if (appKey.isEmpty) {
      throw const WebsiteMigrationException(
        'The source deployment app key could not be resolved.',
      );
    }
    final targetDetail = await _targetAppApi.getAppDetail(appKey);
    if (targetDetail.versions.isEmpty) {
      throw WebsiteMigrationException(
        'No installable version is available for app $appKey.',
      );
    }
    final version = targetDetail.versions.contains(sourceInfo.version)
        ? sourceInfo.version
        : targetDetail.versions.first;
    final config = await _targetAppApi.getAppInstallConfig(
      targetDetail.id,
      version,
    );
    final taskId = _uuid.v4();
    await _targetAppApi.installApp(
      AppInstallReq(
        appDetailId: config.id,
        params: _buildTargetAppParams(
          config,
          sourceInfo,
          targetDatabaseHost: plan.sourceDatabase == null
              ? null
              : plan.targetDatabaseInstance,
        ),
        name: sourceInfo.name,
        version: version,
        taskID: taskId,
        advanced: sourceParams.advanced,
        cpuQuota: sourceParams.cpuQuota.toInt(),
        memoryLimit: sourceParams.memoryLimit.toInt(),
        memoryUnit: sourceParams.memoryUnit,
        containerName: sourceParams.containerName,
        allowPort: sourceParams.allowPort,
        editCompose: sourceParams.editCompose,
        dockerCompose: sourceParams.dockerCompose,
        appID: targetDetail.id.toString(),
        gpuConfig: sourceParams.gpuConfig,
        specifyIP: sourceParams.specifyIP ?? '',
        restartPolicy: sourceParams.restartPolicy,
        hostMode: sourceParams.hostMode,
        webUI: sourceParams.webUI,
        type: targetDetail.type,
        appKey: targetDetail.key,
      ),
    );
    await _targetWaiter.waitFor(
      taskId,
      subject: 'Install target app ${sourceInfo.name}',
    );
    final targetApp = await _findTargetInstalledApp(sourceInfo.name);
    if (targetApp == null) {
      throw WebsiteMigrationException(
        'Target app ${sourceInfo.name} was not found after installation.',
      );
    }
    return targetApp.id;
  }

  Map<String, dynamic> _buildTargetAppParams(
    AppInstallConfigDto config,
    AppInstalledInfoDto sourceInfo, {
    String? targetDatabaseHost,
  }) {
    final params = <String, dynamic>{};
    for (final field in config.params.formFields) {
      final key = field.envKey;
      if (key.isEmpty) continue;
      // Host/port values are panel-local. The target panel must resolve the
      // target database service itself.
      if (key == 'PANEL_DB_HOST' || key == 'PANEL_DB_PORT') continue;
      final sourceValue = sourceInfo.env[key];
      if (sourceValue != null && sourceValue.isNotEmpty) {
        params[key] = sourceValue;
        continue;
      }
      final defaultValue = field.defaultValue;
      if (defaultValue != null && defaultValue.toString().isNotEmpty) {
        params[key] = defaultValue;
        continue;
      }
      if (!field.required) continue;
      if (field.values?.isNotEmpty == true) {
        params[key] = field.values!.first.value;
      } else if (key.toUpperCase().contains('PASSWORD')) {
        params[key] = _uuid.v4().replaceAll('-', '');
      } else if (key.toUpperCase().contains('PORT')) {
        params[key] = sourceInfo.httpPort;
      }
    }
    if (targetDatabaseHost != null && targetDatabaseHost.isNotEmpty) {
      params['PANEL_DB_HOST'] = targetDatabaseHost;
      params['PANEL_DB_HOST_NAME'] = targetDatabaseHost;
    }
    return params;
  }

  Future<AppInstalledDto?> _findTargetInstalledApp(String name) async {
    for (var attempt = 0; attempt < 60; attempt++) {
      final apps = await _fetchInstalledApps(_targetAppApi);
      final match = apps.where((app) => app.name == name).firstOrNull;
      if (match != null) return match;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    return null;
  }

  Future<int> _installTargetRuntime(WebsiteMigrationPlan plan) async {
    final sourceRuntimeId =
        plan.sourceDetail?.website.runtimeId ?? plan.source.runtimeId;
    if (sourceRuntimeId <= 0) {
      throw const WebsiteMigrationException(
        'The source runtime could not be resolved.',
      );
    }
    final sourceRuntime = await _sourceRuntimeApi.getRuntime(sourceRuntimeId);
    if (sourceRuntime.appDetailID <= 0) {
      throw const WebsiteMigrationException(
        'The source runtime app could not be resolved.',
      );
    }
    final sourceAppDetail = await _sourceAppApi.getAppDetailById(
      sourceRuntime.appDetailID,
    );
    final targetDetail = await _targetAppApi.getAppDetail(sourceAppDetail.key);
    if (targetDetail.versions.isEmpty) {
      throw WebsiteMigrationException(
        'No installable version is available for runtime app ${sourceAppDetail.key}.',
      );
    }
    final version = targetDetail.versions.contains(sourceRuntime.version)
        ? sourceRuntime.version
        : targetDetail.versions.first;
    final runtimeConfig = await _targetAppApi.getAppRuntimeConfig(
      targetDetail.id,
      version,
    );
    await _targetRuntimeApi.createRuntime(
      RuntimeCreateReq(
        name: sourceRuntime.name,
        appDetailID: runtimeConfig.id,
        image: sourceRuntime.image,
        params: sourceRuntime.params ?? const {},
        type: sourceRuntime.type,
        resource: sourceRuntime.resource,
        appID: targetDetail.id,
        version: version,
        source: sourceRuntime.source,
        codeDir: sourceRuntime.codeDir,
        port: int.tryParse(sourceRuntime.port),
        environments: sourceRuntime.environments,
        volumes: sourceRuntime.volumes,
        extraHosts: sourceRuntime.extraHosts,
        remark: sourceRuntime.remark,
      ),
    );
    for (var attempt = 0; attempt < 60; attempt++) {
      final runtimes = await _fetchRuntimes(_targetRuntimeApi);
      final match = runtimes
          .where((runtime) => runtime.name == sourceRuntime.name)
          .firstOrNull;
      if (match != null) return match.id;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw WebsiteMigrationException(
      'Target runtime ${sourceRuntime.name} was not found after creation.',
    );
  }

  Future<void> _backupTargetWebsite(WebsiteDto target) async {
    final alias = _alias(target);
    final taskId = _uuid.v4();
    await _targetBackupApi.backupWebsite(
      name: alias,
      detailName: alias,
      secret: '',
      taskID: taskId,
      description: 'OneDash pre-migration backup of $alias',
    );
    await _targetWaiter.waitFor(
      taskId,
      subject: 'Backup conflicting target website $alias',
    );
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

  Future<SslManageDto?> _findTargetSsl(String primaryDomain) async {
    final page = await _targetWebsiteApi.searchSsl({
      'page': 1,
      'pageSize': 100,
      'primaryDomain': primaryDomain,
    });
    return page.items
        .where(
          (ssl) =>
              ssl.primaryDomain.toLowerCase() == primaryDomain.toLowerCase(),
        )
        .firstOrNull;
  }

  Future<void> _enableWebsiteHttps(int websiteId, int sslId) async {
    await _targetWebsiteApi.updateWebsiteHttps(websiteId, {
      'websiteId': websiteId,
      'enable': true,
      'websiteSSLId': sslId,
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

  bool _isSupportedWebsiteDatabaseType(String databaseType) {
    final type = databaseType.toLowerCase();
    return type == 'mysql' || type == 'mariadb' || type == 'postgresql';
  }

  Future<DatabaseSearchItemDto?> _findSourceDatabase(
    int databaseId,
    String databaseType,
  ) {
    if (!_isSupportedWebsiteDatabaseType(databaseType)) {
      return Future<DatabaseSearchItemDto?>.value(null);
    }
    return _findDatabase(
      _sourceDatabaseApi,
      databaseType: databaseType,
      databaseId: databaseId,
    );
  }

  Future<DatabaseSearchItemDto?> _findTargetDatabase(
    String name,
    String databaseType, {
    String? instanceName,
  }) {
    return _findDatabase(
      _targetDatabaseApi,
      databaseType: databaseType,
      databaseName: name,
      instanceName: instanceName,
    );
  }

  Future<DatabaseSearchItemDto?> _findPlannedTargetDatabase(
    WebsiteMigrationPlan plan,
  ) async {
    final source = plan.sourceDatabase;
    final instanceName = plan.targetDatabaseInstance;
    if (source == null || instanceName == null || instanceName.isEmpty) {
      return null;
    }
    final databaseType = plan.targetDatabaseType ?? plan.source.dbType;
    final databaseName = plan.targetDatabaseName ?? source.name;
    return _findTargetDatabase(
      databaseName,
      databaseType,
      instanceName: instanceName,
    );
  }

  Future<DatabaseInstanceDto?> _findTargetDatabaseInstance(
    String preferredName,
    String databaseType, {
    bool requirePreferred = false,
  }) async {
    if (!_isSupportedWebsiteDatabaseType(databaseType)) return null;
    final type = databaseType.toLowerCase();
    final instanceTypes = type == 'postgresql'
        ? 'postgresql'
        : 'mysql,mariadb';
    final instances = await _targetDatabaseApi.listInstances(instanceTypes);
    final preferred = instances
        .where((instance) => instance.name == preferredName)
        .firstOrNull;
    if (preferred != null || requirePreferred || instances.isEmpty) {
      return preferred;
    }
    return instances.first;
  }

  Future<DatabaseInstanceDto> _resolveTargetDatabaseInstance(
    WebsiteMigrationPlan plan,
  ) async {
    final instanceName = plan.targetDatabaseInstance;
    final databaseType =
        plan.targetDatabaseType ?? plan.sourceDatabase?.dbType ?? "";
    if (instanceName == null || instanceName.isEmpty) {
      throw const WebsiteMigrationException(
        'The target database instance is unavailable.',
      );
    }
    final instance = await _findTargetDatabaseInstance(
      instanceName,
      databaseType,
      requirePreferred: true,
    );
    if (instance == null) {
      throw WebsiteMigrationException(
        'Target database instance $instanceName was not found.',
      );
    }
    return instance;
  }

  Future<void> _backupTargetDatabase(WebsiteMigrationPlan plan) async {
    final instance = await _resolveTargetDatabaseInstance(plan);
    final databaseName =
        plan.targetDatabaseName ?? plan.sourceDatabase?.name ?? "";
    if (databaseName.isEmpty) {
      throw const WebsiteMigrationException(
        'The target database backup parameters are incomplete.',
      );
    }
    final type = instance.type;
    final taskId = _uuid.v4();
    await _targetBackupApi.backupDatabase(
      type: type,
      name: instance.database,
      detailName: databaseName,
      secret: '',
      taskID: taskId,
      description: 'OneDash pre-migration backup of $databaseName',
    );
    for (var attempt = 0; attempt < 300; attempt++) {
      final page = await _targetBackupApi.searchRecords(
        BackupRecordSearchReq(
          page: 1,
          pageSize: 50,
          type: type,
          name: instance.database,
          detailName: databaseName,
        ),
      );
      final record = page.items
          .where((item) => item.taskID == taskId)
          .firstOrNull;
      if (record != null) {
        final status = record.status.toLowerCase();
        if (status == 'success') return;
        if (status == 'failed' || status == 'error') {
          throw WebsiteMigrationException(
            'Target database backup $databaseName failed: ${record.message}',
          );
        }
      }
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw WebsiteMigrationException(
      'Target database backup $databaseName timed out.',
    );
  }

  Future<int> _createTargetDatabase(WebsiteMigrationPlan plan) async {
    final source = plan.sourceDatabase;
    final instance = await _resolveTargetDatabaseInstance(plan);
    final databaseType =
        plan.targetDatabaseType ?? plan.source.dbType;
    final databaseName = plan.targetDatabaseName ?? source?.name ?? "";
    if (source == null || databaseName.isEmpty) {
      throw const WebsiteMigrationException(
        'The target database creation parameters are incomplete.',
      );
    }
    final type = databaseType.toLowerCase();
    final username = source.username.trim().isNotEmpty
        ? source.username.trim()
        : _generatedDatabaseUsername(databaseName);
    final password = source.password.trim().isNotEmpty
        ? source.password.trim()
        : const Uuid().v4().replaceAll('-', '');
    if (type == 'postgresql') {
      await _targetDatabaseApi.createPgDatabase({
        'name': databaseName,
        'from': instance.from,
        'database': instance.database,
        'format': 'UTF8',
        'username': username,
        'password': password,
        'superUser': source.superUser ?? false,
      });
    } else if (type == 'mysql' || type == 'mariadb') {
      await _targetDatabaseApi.createDatabase({
        'name': databaseName,
        'from': instance.from,
        'database': instance.database,
        'format': source.format.isEmpty ? 'utf8mb4' : source.format,
        'collation': source.collation,
        'username': username,
        'password': password,
        'permission': source.permission.isEmpty ? '%' : source.permission,
      });
    } else {
      throw WebsiteMigrationException(
        'Creating a target database for type $databaseType is not supported.',
      );
    }
    for (var attempt = 0; attempt < 30; attempt++) {
      final created = await _findTargetDatabase(
        databaseName,
        databaseType,
        instanceName: instance.name,
      );
      if (created != null) return created.id;
      await Future<void>.delayed(const Duration(seconds: 2));
    }
    throw WebsiteMigrationException(
      'Target database $databaseName was not found after creation.',
    );
  }

  String _generatedDatabaseUsername(String databaseName) {
    final sanitized = databaseName.replaceAll(RegExp('[^a-zA-Z0-9_]'), '_');
    final username = 'mig_$sanitized';
    return username.length <= 32 ? username : username.substring(0, 32);
  }

  Future<DatabaseSearchItemDto?> _findDatabase(
    DatabaseApi api, {
    required String databaseType,
    int? databaseId,
    String? databaseName,
    String? instanceName,
  }) async {
    final type = databaseType.toLowerCase();
    if (!_isSupportedWebsiteDatabaseType(type)) return null;
    final isPostgres = type == 'postgresql';
    final instanceTypes = isPostgres ? 'postgresql' : 'mysql,mariadb';
    final instances = await api.listInstances(instanceTypes);
    for (final instance in instances) {
      if (instanceName != null && instance.name != instanceName) continue;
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
