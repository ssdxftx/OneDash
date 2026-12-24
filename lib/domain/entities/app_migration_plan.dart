import '../../data/dto/app/app_detail_dto.dart';
import '../../data/dto/app/app_install_config_dto.dart';
import '../../data/dto/app/app_installed_dto.dart';
import '../../data/dto/app/app_installed_info_dto.dart';
import '../../data/dto/app/app_installed_params_dto.dart';

enum MigrationSeverity { warning, blocking }

class MigrationIssue {
  const MigrationIssue({
    required this.code,
    required this.severity,
    this.subject = '',
  });

  final String code;
  final MigrationSeverity severity;
  final String subject;

  bool get isBlocking => severity == MigrationSeverity.blocking;
}

class MigrationDataScope {
  const MigrationDataScope({
    this.appPath = true,
    this.databases = const [],
    this.redis = false,
    this.externalVolumes = false,
  });

  final bool appPath;
  final List<String> databases;
  final bool redis;
  final bool externalVolumes;
}

class MigrationOptions {
  const MigrationOptions({
    this.allowDatabaseOverwrite = false,
    this.allowVersionMismatch = false,
    this.allowPortConflict = false,
    this.allowDatabaseInstall = false,
    this.allowNameConflict = false,
    this.stopSourceForBackup = false,
  });

  final bool allowDatabaseOverwrite;
  final bool allowVersionMismatch;
  final bool allowPortConflict;
  final bool allowDatabaseInstall;
  final bool allowNameConflict;
  final bool stopSourceForBackup;
}

class MigrationAppPlan {
  const MigrationAppPlan({
    required this.source,
    this.targetInstalled,
    this.targetDetail,
    this.targetConfig,
    this.targetVersion,
    this.targetDatabaseApp,
    this.targetDatabaseDetail,
    this.targetDatabaseConfig,
    this.targetDatabaseName,
    this.targetHttpPort,
    this.targetHttpsPort,
    this.sourceInfo,
    this.sourceParams,
    this.dataScope = const MigrationDataScope(),
    this.issues = const [],
  });

  final AppInstalledDto source;
  final AppInstalledDto? targetInstalled;
  final AppDetailDto? targetDetail;
  final AppInstallConfigDto? targetConfig;
  final String? targetVersion;
  final AppInstalledDto? targetDatabaseApp;
  final AppDetailDto? targetDatabaseDetail;
  final AppInstallConfigDto? targetDatabaseConfig;
  final String? targetDatabaseName;
  final int? targetHttpPort;
  final int? targetHttpsPort;
  final AppInstalledInfoDto? sourceInfo;
  final AppInstalledParamsDto? sourceParams;
  final MigrationDataScope dataScope;
  final List<MigrationIssue> issues;

  String get sourceKey =>
      source.appKey.isNotEmpty ? source.appKey : source.name;

  bool get canRun => issues.every((issue) => !issue.isBlocking);

  bool canRunWith(MigrationOptions options) {
    return issues.every((issue) {
      if (!issue.isBlocking) return true;
      return switch (issue.code) {
        'target_database_conflict' => options.allowDatabaseOverwrite,
        'version_mismatch' => options.allowVersionMismatch,
        'port_conflict' => options.allowPortConflict,
        'target_database_missing' =>
          options.allowDatabaseInstall &&
              targetDatabaseDetail != null &&
              targetDatabaseConfig != null,
        'target_name_conflict' => options.allowNameConflict,
        _ => false,
      };
    });
  }
}

class MigrationPlan {
  const MigrationPlan({required this.apps, this.issues = const []});

  final List<MigrationAppPlan> apps;
  final List<MigrationIssue> issues;

  bool get canRun =>
      apps.every((app) => app.canRun) &&
      issues.every((issue) => !issue.isBlocking);

  bool canRunWith(MigrationOptions options) =>
      apps.every((app) => app.canRunWith(options)) &&
      issues.every((issue) => !issue.isBlocking);
}

enum MigrationStage {
  installingTarget,
  installingTargetDatabase,
  creatingTargetDatabase,
  backingUp,
  backingUpTargetDatabase,
  downloading,
  uploading,
  recovering,
  verifying,
  cleaning,
  done,
}

class MigrationProgress {
  const MigrationProgress({
    required this.stage,
    this.progress,
    this.detail = '',
  });

  final MigrationStage stage;
  final double? progress;
  final String detail;
}

class MigrationAppResult {
  const MigrationAppResult({
    required this.targetInstallId,
    required this.recordFileName,
  });

  final int targetInstallId;
  final String recordFileName;
}
