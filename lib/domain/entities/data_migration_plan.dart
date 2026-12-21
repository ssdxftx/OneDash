import '../../data/dto/container/container_search_dto.dart';
import '../../data/dto/website/website_detail_dto.dart';
import '../../data/dto/website/website_domain_req.dart';
import '../../data/dto/website/website_dto.dart';
import 'app_migration_plan.dart';

class WebsiteMigrationOptions {
  const WebsiteMigrationOptions({
    this.allowNameConflict = false,
    this.stopSourceForBackup = false,
  });

  final bool allowNameConflict;
  final bool stopSourceForBackup;
}

class WebsiteMigrationPlan {
  const WebsiteMigrationPlan({
    required this.source,
    this.targetWebsite,
    this.sourceDetail,
    this.targetAppInstallId,
    this.targetRuntimeId,
    this.targetGroupId,
    this.domains = const [],
    this.dataScope = const MigrationDataScope(appPath: true),
    this.issues = const [],
  });

  final WebsiteDto source;
  final WebsiteDto? targetWebsite;
  final WebsiteDetailDto? sourceDetail;
  final int? targetAppInstallId;
  final int? targetRuntimeId;
  final int? targetGroupId;
  final List<WebsiteDomainReq> domains;
  final MigrationDataScope dataScope;
  final List<MigrationIssue> issues;

  bool get canRun => issues.every((issue) => !issue.isBlocking);

  bool canRunWith(WebsiteMigrationOptions options) {
    return issues.every((issue) {
      if (!issue.isBlocking) return true;
      return switch (issue.code) {
        'target_name_conflict' => options.allowNameConflict,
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
