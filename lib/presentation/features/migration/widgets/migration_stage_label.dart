import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../domain/entities/app_migration_plan.dart';

String migrationStageLabel(AppLocalizations l10n, MigrationStage stage) {
  return switch (stage) {
    MigrationStage.installingTarget => l10n.migration_stage_installingTarget,
    MigrationStage.installingTargetDatabase =>
      l10n.migration_stage_installingTargetDatabase,
    MigrationStage.creatingTargetDatabase =>
      l10n.migration_stage_creatingTargetDatabase,
    MigrationStage.backingUp => l10n.migration_stage_backingUp,
    MigrationStage.backingUpTargetDatabase =>
      l10n.migration_stage_backingUpTargetDatabase,
    MigrationStage.downloading => l10n.migration_stage_downloading,
    MigrationStage.uploading => l10n.migration_stage_uploading,
    MigrationStage.recovering => l10n.migration_stage_recovering,
    MigrationStage.verifying => l10n.migration_stage_verifying,
    MigrationStage.cleaning => l10n.migration_stage_cleaning,
    MigrationStage.done => l10n.migration_stage_done,
  };
}
