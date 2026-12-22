import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/network/dio_client_provider.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/services/app_migration_service.dart';
import '../../../../domain/entities/app_migration_plan.dart';
import '../../../../domain/entities/server.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/app_icon.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/states/error_toast.dart';
import '../../servers/providers/servers_provider.dart';

class AppMigrationPage extends ConsumerStatefulWidget {
  const AppMigrationPage({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<AppMigrationPage> createState() => _AppMigrationPageState();
}

class _AppMigrationPageState extends ConsumerState<AppMigrationPage> {
  AppMigrationService? _service;
  MigrationPlan? _plan;
  int? _targetId;
  final Set<int> _selected = <int>{};
  final Map<int, MigrationAppResult> _results = <int, MigrationAppResult>{};
  final Map<int, String> _failures = <int, String>{};
  MigrationProgress? _progress;
  String? _activeApp;
  bool _scanning = false;
  bool _running = false;
  bool _advanced = false;
  bool _stopSource = false;

  MigrationOptions get _options => MigrationOptions(
    allowDatabaseOverwrite: _advanced,
    allowVersionMismatch: _advanced,
    allowPortConflict: _advanced,
    allowDatabaseInstall: _advanced,
    allowNameConflict: _advanced,
    stopSourceForBackup: _stopSource,
  );

  Future<void> _scan() async {
    final targetId = _targetId;
    if (targetId == null) {
      AppToast.warning(
        context,
        AppLocalizations.of(context).migration_targetRequired,
      );
      return;
    }
    setState(() {
      _scanning = true;
      _plan = null;
      _selected.clear();
      _results.clear();
      _failures.clear();
      _progress = null;
    });
    try {
      final sourceClient = await ref.read(
        dioClientProvider(widget.serverId).future,
      );
      final targetClient = await ref.read(dioClientProvider(targetId).future);
      final tempDir = await getTemporaryDirectory();
      final service = AppMigrationService(
        sourceClient: sourceClient,
        targetClient: targetClient,
        tempDir: tempDir,
      );
      final plan = await service.scan();
      if (!mounted || _targetId != targetId) return;
      setState(() {
        _service = service;
        _plan = plan;
        _selected.addAll(
          plan.apps
              .where((app) => app.canRunWith(_options))
              .map((app) => app.source.id),
        );
      });
    } catch (error) {
      if (!mounted) return;
      showErrorToast(context, error);
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _run() async {
    final service = _service;
    final plan = _plan;
    if (service == null || plan == null || _targetId == null) return;
    final selected = plan.apps
        .where((app) => _selected.contains(app.source.id))
        .toList();
    if (selected.isEmpty) {
      AppToast.warning(
        context,
        AppLocalizations.of(context).migration_noSelection,
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final message = [
      l10n.migration_confirmBody,
      if (_advanced) l10n.migration_advancedConfirmBody,
      if (_stopSource) l10n.migration_consistencyConfirmBody,
    ].join('\n\n');
    final confirmed = await showConfirmSheet(
      context,
      title: l10n.migration_confirmTitle,
      message: message,
      confirmLabel: l10n.migration_run,
      cancelLabel: l10n.migration_cancel,
      danger: false,
    );
    if (!confirmed || !mounted) return;

    setState(() {
      _running = true;
      _results.clear();
      _failures.clear();
      _progress = null;
      _activeApp = null;
    });
    var failures = 0;
    for (final app in selected) {
      if (!mounted) return;
      setState(() => _activeApp = app.source.displayName);
      try {
        final result = await service.migrate(
          app,
          options: _options,
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress);
          },
        );
        if (!mounted) return;
        setState(() {
          _results[app.source.id] = result;
          _selected.remove(app.source.id);
        });
      } catch (error) {
        failures++;
        if (!mounted) return;
        setState(() => _failures[app.source.id] = error.toString());
      }
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _progress = null;
      _activeApp = null;
    });
    if (failures == 0) {
      AppToast.success(context, l10n.migration_completed);
    } else {
      AppToast.error(context, l10n.migration_failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final servers = ref.watch(serversProvider).valueOrNull ?? const <Server>[];
    final targets = servers
        .where((server) => server.id != widget.serverId)
        .toList(growable: false);
    final targetIds = targets.map((server) => server.id).toSet();
    final selectedTarget = targetIds.contains(_targetId) ? _targetId : null;
    final plan = _plan;
    final options = _options;
    final ready =
        plan?.apps.where((app) => app.canRunWith(options)).length ?? 0;
    final blocked = (plan?.apps.length ?? 0) - ready;
    final selectedCount = _selected.length;

    return Scaffold(
      appBar: AppBarLarge(
        title: l10n.migration_title,
        subtitle: l10n.migration_subtitle,
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          context.pagePadding,
          AppTokens.s16,
          context.pagePadding,
          AppTokens.bottomNavClearance + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          TonalCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.migration_sourceServer,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppTokens.s4),
                Text(
                  _serverName(servers, widget.serverId),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppTokens.s16),
                Text(
                  l10n.migration_targetServer,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppTokens.s4),
                if (targets.isEmpty)
                  Text(
                    l10n.migration_noTarget,
                    style: Theme.of(context).textTheme.bodySmall,
                  )
                else
                  DropdownButton<int>(
                    value: selectedTarget,
                    isExpanded: true,
                    hint: Text(l10n.migration_targetHint),
                    items: [
                      for (final server in targets)
                        DropdownMenuItem<int>(
                          value: server.id,
                          child: Text(
                            server.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _scanning || _running
                        ? null
                        : (value) => setState(() {
                            _targetId = value;
                            _plan = null;
                            _service = null;
                            _selected.clear();
                            _results.clear();
                            _failures.clear();
                          }),
                  ),
                const SizedBox(height: AppTokens.s16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: selectedTarget == null || _scanning || _running
                        ? null
                        : _scan,
                    icon: _scanning
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(TablerIcons.search),
                    label: Text(
                      _scanning ? l10n.migration_scanning : l10n.migration_scan,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_advanced),
                  subtitle: Text(l10n.migration_advancedHint),
                  value: _advanced,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() {
                          _advanced = value;
                          if (plan == null) return;
                          final nextOptions = _options;
                          _selected.removeWhere((id) {
                            final app = plan.apps
                                .where((item) => item.source.id == id)
                                .firstOrNull;
                            return app == null || !app.canRunWith(nextOptions);
                          });
                          if (value) {
                            _selected.addAll(
                              plan.apps
                                  .where(
                                    (app) =>
                                        app.canRunWith(nextOptions) &&
                                        !app.canRun,
                                  )
                                  .map((app) => app.source.id),
                            );
                          }
                        }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_consistency),
                  subtitle: Text(l10n.migration_consistencyHint),
                  value: _stopSource,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() => _stopSource = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s16),
          if (plan == null)
            TonalCard(
              child: Row(
                children: [
                  const Icon(TablerIcons.arrows_exchange),
                  const SizedBox(width: AppTokens.s12),
                  Expanded(
                    child: Text(
                      selectedTarget == null
                          ? l10n.migration_noTarget
                          : l10n.migration_scan,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.migration_planSummary(ready, blocked),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                TextButton(
                  onPressed: _running
                      ? null
                      : () => setState(() {
                          _selected
                            ..clear()
                            ..addAll(
                              plan.apps
                                  .where((app) => app.canRunWith(options))
                                  .map((app) => app.source.id),
                            );
                        }),
                  child: Text(l10n.migration_selectAll),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.s8),
            if (plan.apps.isEmpty)
              TonalCard(
                child: Text(
                  l10n.migration_noApps,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              for (final app in plan.apps) ...[
                _MigrationPlanTile(
                  serverId: widget.serverId,
                  plan: app,
                  selected: _selected.contains(app.source.id),
                  enabled:
                      !_running &&
                      app.canRunWith(options) &&
                      _results[app.source.id] == null,
                  result: _results[app.source.id],
                  failure: _failures[app.source.id],
                  onChanged: (value) {
                    setState(() {
                      if (value) {
                        _selected.add(app.source.id);
                      } else {
                        _selected.remove(app.source.id);
                      }
                    });
                  },
                ),
                const SizedBox(height: AppTokens.s8),
              ],
            if (_running) ...[
              const SizedBox(height: AppTokens.s8),
              TonalCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_activeApp != null)
                      Text(
                        _activeApp!,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    if (_progress != null) ...[
                      const SizedBox(height: AppTokens.s4),
                      Text(
                        _stageLabel(l10n, _progress!.stage),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: AppTokens.s12),
                    const LinearProgressIndicator(),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppTokens.s16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _running || selectedCount == 0 ? null : _run,
                icon: const Icon(TablerIcons.arrows_exchange),
                label: Text(
                  _running
                      ? l10n.migration_running
                      : '${l10n.migration_run} ($selectedCount)',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _serverName(List<Server> servers, int id) {
    for (final server in servers) {
      if (server.id == id) return server.displayName;
    }
    return '#$id';
  }
}

class _MigrationPlanTile extends StatelessWidget {
  const _MigrationPlanTile({
    required this.serverId,
    required this.plan,
    required this.selected,
    required this.enabled,
    required this.onChanged,
    this.result,
    this.failure,
  });

  final int serverId;
  final MigrationAppPlan plan;
  final bool selected;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final MigrationAppResult? result;
  final String? failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final source = plan.source;
    final scheme = theme.colorScheme;
    final issues = plan.issues;
    final scope = plan.dataScope;
    return TonalCard(
      padding: const EdgeInsets.all(AppTokens.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: selected,
            onChanged: enabled ? (value) => onChanged(value ?? false) : null,
          ),
          const SizedBox(width: AppTokens.s4),
          AppIcon(
            name: source.displayName,
            icon: source.icon,
            size: AppTokens.iconAppSmall,
            cacheKey: '$serverId-${source.appKey}',
          ),
          const SizedBox(width: AppTokens.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        source.displayName,
                        style: theme.textTheme.titleSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (result != null)
                      Icon(
                        TablerIcons.circle_check,
                        size: AppTokens.iconSmall,
                        color: scheme.primary,
                      )
                    else if (failure != null)
                      Icon(
                        TablerIcons.alert_circle,
                        size: AppTokens.iconSmall,
                        color: scheme.error,
                      ),
                  ],
                ),
                Text(
                  '${source.name} · ${source.version}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppTokens.s8),
                Wrap(
                  spacing: AppTokens.s8,
                  runSpacing: AppTokens.s4,
                  children: [
                    _ScopeChip(label: l10n.migration_appPath),
                    if (scope.databases.isNotEmpty)
                      _ScopeChip(
                        label:
                            '${l10n.migration_databases}: ${scope.databases.join(', ')}',
                      ),
                    if (scope.redis) _ScopeChip(label: l10n.migration_redis),
                    if (scope.externalVolumes)
                      _ScopeChip(label: l10n.migration_externalVolumes),
                  ],
                ),
                if (issues.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.s8),
                  for (final issue in issues)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '• ${_issueLabel(l10n, issue)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: issue.isBlocking
                              ? scheme.error
                              : scheme.tertiary,
                        ),
                      ),
                    ),
                ],
                if (result != null) ...[
                  const SizedBox(height: AppTokens.s4),
                  Text(
                    l10n.migration_completed,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.primary,
                    ),
                  ),
                ],
                if (failure != null) ...[
                  const SizedBox(height: AppTokens.s4),
                  Text(
                    failure!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.error,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScopeChip extends StatelessWidget {
  const _ScopeChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.s8,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTokens.rXs),
      ),
      child: Text(label, style: Theme.of(context).textTheme.labelSmall),
    );
  }
}

String _stageLabel(AppLocalizations l10n, MigrationStage stage) {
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

String _issueLabel(AppLocalizations l10n, MigrationIssue issue) {
  return switch (issue.code) {
    'target_app_missing' => l10n.migration_issue_targetAppMissing(
      issue.subject,
    ),
    'version_mismatch' => l10n.migration_issue_versionMismatch(issue.subject),
    'target_name_conflict' => l10n.migration_issue_targetNameConflict(
      issue.subject,
    ),
    'source_info_unavailable' => l10n.migration_issue_sourceInfoUnavailable,
    'source_params_unavailable' => l10n.migration_issue_sourceParamsUnavailable,
    'target_install_config_missing' =>
      l10n.migration_issue_targetInstallConfigMissing,
    'missing_required_param' => l10n.migration_issue_missingRequiredParam(
      issue.subject,
    ),
    'target_database_missing' => l10n.migration_issue_targetDatabaseMissing(
      issue.subject,
    ),
    'target_database_install_unavailable' =>
      l10n.migration_issue_targetDatabaseInstallUnavailable(issue.subject),
    'target_database_conflict' => l10n.migration_issue_targetDatabaseConflict(
      issue.subject,
    ),
    'target_database_check_failed' =>
      l10n.migration_issue_targetDatabaseCheckFailed(issue.subject),
    'target_redis_missing' => l10n.migration_issue_targetRedisMissing,
    'database_server_unsupported' =>
      l10n.migration_issue_databaseServerUnsupported,
    'external_database_unsupported' =>
      l10n.migration_issue_externalDatabaseUnsupported(issue.subject),
    'source_database_name_missing' =>
      l10n.migration_issue_sourceDatabaseNameMissing,
    'host_network_unsupported' => l10n.migration_issue_hostNetworkUnsupported,
    'gpu_unsupported' => l10n.migration_issue_gpuUnsupported,
    'custom_compose_unsupported' =>
      l10n.migration_issue_customComposeUnsupported,
    'external_volumes_may_be_skipped' =>
      l10n.migration_issue_externalVolumesMayBeSkipped,
    'redis_data_not_backed_up' => l10n.migration_issue_redisDataNotBackedUp,
    'port_conflict' => l10n.migration_issue_portConflict(issue.subject),
    _ => l10n.migration_issue_unknown,
  };
}
