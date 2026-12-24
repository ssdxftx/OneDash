import '../../data/dto/container/container_search_dto.dart';
import '../../data/dto/container/container_compose_dto.dart';
import '../../data/dto/database/database_instance_dto.dart';
import '../../data/dto/website/website_detail_dto.dart';
import '../../data/dto/website/website_domain_req.dart';
import '../../data/dto/website/website_dto.dart';
import 'app_migration_plan.dart';

class WebsiteMigrationOptions {
  const WebsiteMigrationOptions({
    this.allowNameConflict = false,
    this.allowSslDowngrade = false,
    this.stopSourceForBackup = false,
    this.allowCreateTargetDependencies = false,
    this.allowCreateTargetDatabase = false,
    this.allowDatabaseOverwrite = false,
  });

  final bool allowNameConflict;
  final bool allowSslDowngrade;
  final bool stopSourceForBackup;
  final bool allowCreateTargetDependencies;
  final bool allowCreateTargetDatabase;
  final bool allowDatabaseOverwrite;
}

class WebsiteMigrationPlan {
  const WebsiteMigrationPlan({
    required this.source,
    this.targetWebsite,
    this.sourceDetail,
    this.targetAppInstallId,
    this.targetRuntimeId,
    this.targetDatabaseId,
    this.sourceDatabase,
    this.targetDatabaseInstance,
    this.targetDatabaseType,
    this.targetDatabaseName,
    this.targetSslId,
    this.targetGroupId,
    this.targetParentWebsiteId,
    this.domains = const [],
    this.dataScope = const MigrationDataScope(appPath: true),
    this.issues = const [],
  });

  final WebsiteDto source;
  final WebsiteDto? targetWebsite;
  final WebsiteDetailDto? sourceDetail;
  final int? targetAppInstallId;
  final int? targetRuntimeId;
  final int? targetDatabaseId;
  final DatabaseSearchItemDto? sourceDatabase;
  final String? targetDatabaseInstance;
  final String? targetDatabaseType;
  final String? targetDatabaseName;
  final int? targetSslId;
  final int? targetGroupId;
  final int? targetParentWebsiteId;
  final List<WebsiteDomainReq> domains;
  final MigrationDataScope dataScope;
  final List<MigrationIssue> issues;

  bool get canRun => issues.every((issue) => !issue.isBlocking);

  bool canRunWith(WebsiteMigrationOptions options) {
    return issues.every((issue) {
      if (!issue.isBlocking) return true;
      return switch (issue.code) {
        'target_name_conflict' => options.allowNameConflict,
        'website_ssl_unsupported' => options.allowSslDowngrade,
        'target_app_missing' => options.allowCreateTargetDependencies,
        'target_runtime_missing' => options.allowCreateTargetDependencies,
        'target_database_record_missing' => options.allowCreateTargetDatabase,
        'target_database_conflict' => options.allowDatabaseOverwrite,
        _ => false,
      };
    });
  }
}

class WebsiteMigrationResult {
  const WebsiteMigrationResult({
    required this.targetWebsiteId,
    required this.recordFileName,
  });

  final int targetWebsiteId;
  final String recordFileName;
}

class ContainerMigrationOptions {
  const ContainerMigrationOptions({
    this.allowNameConflict = false,
    this.stopSourceForBackup = false,
  });

  final bool allowNameConflict;
  final bool stopSourceForBackup;
}

class ContainerMigrationPlan {
  const ContainerMigrationPlan({
    required this.source,
    this.targetContainer,
    this.issues = const [],
  });

  final ContainerItemDto source;
  final ContainerItemDto? targetContainer;
  final List<MigrationIssue> issues;

  bool get canRun => issues.every((issue) => !issue.isBlocking);

  bool canRunWith(ContainerMigrationOptions options) {
    return issues.every((issue) {
      if (!issue.isBlocking) return true;
      return switch (issue.code) {
        'target_name_conflict' => options.allowNameConflict,
        _ => false,
      };
    });
  }
}

class ContainerMigrationResult {
  const ContainerMigrationResult({
    required this.targetName,
    required this.recordFileName,
  });

  final String targetName;
  final String recordFileName;
}

class ComposeMigrationOptions {
  const ComposeMigrationOptions({
    this.allowNameConflict = false,
    this.stopSourceForBackup = false,
  });

  final bool allowNameConflict;
  final bool stopSourceForBackup;
}

class ComposeMigrationPlan {
  const ComposeMigrationPlan({
    required this.source,
    this.targetCompose,
    this.issues = const [],
  });

  final ContainerComposeDto source;
  final ContainerComposeDto? targetCompose;
  final List<MigrationIssue> issues;

  bool get canRun => issues.every((issue) => !issue.isBlocking);

  bool canRunWith(ComposeMigrationOptions options) {
    return issues.every((issue) {
      if (!issue.isBlocking) return true;
      return switch (issue.code) {
        'target_name_conflict' => options.allowNameConflict,
        _ => false,
      };
    });
  }
}

class ComposeMigrationResult {
  const ComposeMigrationResult({
    required this.targetName,
    required this.recordFileName,
  });

  final String targetName;
  final String recordFileName;
}

class DatabaseMigrationOptions {
  const DatabaseMigrationOptions({
    this.allowDatabaseOverwrite = false,
    this.allowCreateTargetDatabase = false,
    this.allowCreateTargetInstance = false,
  });

  final bool allowDatabaseOverwrite;
  final bool allowCreateTargetDatabase;
  final bool allowCreateTargetInstance;
}

class DatabaseMigrationPlan {
  const DatabaseMigrationPlan({
    required this.sourceInstance,
    this.sourceDatabase,
    this.targetInstance,
    this.targetDatabase,
    this.issues = const [],
  });

  final DatabaseInstanceDto sourceInstance;
  final DatabaseSearchItemDto? sourceDatabase;
  final DatabaseInstanceDto? targetInstance;
  final DatabaseSearchItemDto? targetDatabase;
  final List<MigrationIssue> issues;

  String get sourceName => sourceDatabase?.name ?? sourceInstance.database;

  String get key =>
      '${sourceInstance.type}:${sourceInstance.database}:$sourceName';

  bool get canRun => issues.every((issue) => !issue.isBlocking);

  bool canRunWith(DatabaseMigrationOptions options) {
    return issues.every((issue) {
      if (!issue.isBlocking) return true;
      return switch (issue.code) {
        'target_database_conflict' => options.allowDatabaseOverwrite,
        'target_database_missing' => options.allowCreateTargetDatabase,
        'target_database_instance_missing' => options.allowCreateTargetInstance,
        _ => false,
      };
    });
  }
}

class DatabaseMigrationResult {
  const DatabaseMigrationResult({
    required this.targetDatabaseId,
    required this.recordFileName,
    this.createdTargetDatabase = false,
  });

  final int targetDatabaseId;
  final String recordFileName;
  final bool createdTargetDatabase;
}
