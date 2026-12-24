import 'package:flutter/material.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/theme/tokens.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/tonal_card.dart';

/// Entry point for all supported cross-panel migration flows.
class MigrationHubPage extends StatelessWidget {
  const MigrationHubPage({super.key, required this.serverId});

  final int serverId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBarLarge(
        title: l10n.migration_centerTitle,
        subtitle: l10n.migration_centerSubtitle,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          AppTokens.s16,
          context.pagePadding,
          AppTokens.bottomNavClearance + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          _MigrationCard(
            icon: TablerIcons.package,
            title: l10n.migration_title,
            subtitle: l10n.migration_subtitle,
            onTap: () => context.push('/s/$serverId/more/migration/apps'),
          ),
          const SizedBox(height: AppTokens.s12),
          _MigrationCard(
            icon: TablerIcons.world,
            title: l10n.more_websiteMigration,
            subtitle: l10n.more_websiteMigrationSubtitle,
            onTap: () => context.push('/s/$serverId/more/migration/websites'),
          ),
          const SizedBox(height: AppTokens.s12),
          _MigrationCard(
            icon: TablerIcons.box,
            title: l10n.more_containerMigration,
            subtitle: l10n.more_containerMigrationSubtitle,
            onTap: () => context.push('/s/$serverId/more/migration/containers'),
          ),
          const SizedBox(height: AppTokens.s12),
          _MigrationCard(
            icon: TablerIcons.stack_2,
            title: l10n.more_composeMigration,
            subtitle: l10n.more_composeMigrationSubtitle,
            onTap: () => context.push('/s/$serverId/more/migration/compose'),
          ),
          const SizedBox(height: AppTokens.s12),
          _MigrationCard(
            icon: TablerIcons.database,
            title: l10n.more_databaseMigration,
            subtitle: l10n.more_databaseMigrationSubtitle,
            onTap: () => context.push('/s/$serverId/more/migration/databases'),
          ),
        ],
      ),
    );
  }
}

class _MigrationCard extends StatelessWidget {
  const _MigrationCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TonalCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(
            icon,
            size: AppTokens.iconLeading,
            color: context.scheme.primary,
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.titleMedium),
                const SizedBox(height: AppTokens.s4),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            TablerIcons.chevron_right,
            size: AppTokens.iconSmall,
            color: context.scheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }
}
