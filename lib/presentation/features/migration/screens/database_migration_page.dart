import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/network/dio_client_provider.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/services/database_migration_service.dart';
import '../../../../domain/entities/app_migration_plan.dart';
import '../../../../domain/entities/data_migration_plan.dart';
import '../../../../domain/entities/server.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/states/error_toast.dart';
import '../../servers/providers/servers_provider.dart';
import '../widgets/migration_stage_label.dart';

class DatabaseMigrationPage extends ConsumerStatefulWidget {
  const DatabaseMigrationPage({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<DatabaseMigrationPage> createState() =>
      _DatabaseMigrationPageState();
}

class _DatabaseMigrationPageState extends ConsumerState<DatabaseMigrationPage> {
  DatabaseMigrationService? _service;
  List<DatabaseMigrationPlan>? _plans;
  int? _targetId;
  final Set<String> _selected = <String>{};
  final Map<String, DatabaseMigrationResult> _results = {};
  final Map<String, String> _failures = {};
  MigrationProgress? _progress;
  String? _active;
  bool _scanning = false;
  bool _running = false;
  bool _advanced = false;
  bool _overwrite = false;
  bool _create = false;

  DatabaseMigrationOptions get _options => DatabaseMigrationOptions(
    allowDatabaseOverwrite: _advanced && _overwrite,
    allowCreateTargetDatabase: _advanced && _create,
    allowCreateTargetInstance: _advanced && _create,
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
      _plans = null;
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
      final service = DatabaseMigrationService(
        sourceClient: sourceClient,
        targetClient: targetClient,
        tempDir: tempDir,
      );
      final plans = await service.scan();
      if (!mounted || _targetId != targetId) return;
      setState(() {
        _service = service;
        _plans = plans;
        _selected.addAll(
          plans
              .where((plan) => plan.canRunWith(_options))
              .map((plan) => plan.key),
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
    final plans = _plans;
    if (service == null || plans == null || _targetId == null) return;
    final selected = plans
        .where((plan) => _selected.contains(plan.key))
        .toList();
    if (selected.isEmpty) {
      AppToast.warning(
        context,
        AppLocalizations.of(context).migration_databaseNoSelection,
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final message = [
      l10n.migration_databaseConfirmBody,
      if (_advanced) l10n.migration_databaseAdvancedConfirmBody,
      if (_advanced && _overwrite) l10n.migration_databaseOverwriteConfirmBody,
      if (_advanced && _create) l10n.migration_databaseCreateConfirmBody,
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
      _active = null;
    });
    var failures = 0;
    for (final plan in selected) {
      if (!mounted) return;
      setState(() => _active = plan.key);
      try {
        final result = await service.migrate(
          plan,
          options: _options,
          onProgress: (progress) {
            if (!mounted) return;
            setState(() => _progress = progress);
          },
        );
        if (!mounted) return;
        setState(() {
          _results[plan.key] = result;
          _selected.remove(plan.key);
        });
      } catch (error) {
        failures++;
        if (!mounted) return;
        setState(() => _failures[plan.key] = error.toString());
      }
    }
    if (!mounted) return;
    setState(() {
      _running = false;
      _progress = null;
      _active = null;
    });
    if (failures == 0) {
      AppToast.success(context, l10n.migration_completed);
    } else {
      AppToast.error(context, l10n.migration_failed);
    }
  }

  void _applyOptions(List<DatabaseMigrationPlan> plans) {
    final options = _options;
    _selected.removeWhere((key) {
      final plan = plans.where((item) => item.key == key).firstOrNull;
      return plan == null || !plan.canRunWith(options);
    });
    _selected.addAll(
      plans
          .where((plan) => plan.canRunWith(options) && !plan.canRun)
          .map((plan) => plan.key),
    );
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
    final plans = _plans;
    final options = _options;
    final ready = plans?.where((plan) => plan.canRunWith(options)).length ?? 0;
    final blocked = (plans?.length ?? 0) - ready;
    final selectedCount = _selected.length;

    return Scaffold(
      appBar: AppBarLarge(
        title: l10n.migration_databaseTitle,
        subtitle: l10n.migration_databaseSubtitle,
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
                            _plans = null;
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
                      _scanning
                          ? l10n.migration_scanningDatabases
                          : l10n.migration_scanDatabases,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_advanced),
                  subtitle: Text(l10n.migration_databaseAdvancedHint),
                  value: _advanced,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() {
                          _advanced = value;
                          if (!value) {
                            _overwrite = false;
                            _create = false;
                          }
                          if (plans != null) _applyOptions(plans);
                        }),
                ),
                if (_advanced) ...[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.migration_databaseOverwrite),
                    subtitle: Text(l10n.migration_databaseOverwriteHint),
                    value: _overwrite,
                    onChanged: _scanning || _running
                        ? null
                        : (value) => setState(() {
                            _overwrite = value;
                            if (plans != null) _applyOptions(plans);
                          }),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.migration_databaseCreate),
                    subtitle: Text(l10n.migration_databaseCreateHint),
                    value: _create,
                    onChanged: _scanning || _running
                        ? null
                        : (value) => setState(() {
                            _create = value;
                            if (plans != null) _applyOptions(plans);
                          }),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s16),
          if (plans == null)
            TonalCard(
              child: Row(
                children: [
                  const Icon(TablerIcons.database),
                  const SizedBox(width: AppTokens.s12),
                  Expanded(
                    child: Text(
                      selectedTarget == null
                          ? l10n.migration_noTarget
                          : l10n.migration_scanDatabases,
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
                              plans
                                  .where((plan) => plan.canRunWith(options))
                                  .map((plan) => plan.key),
                            );
                        }),
                  child: Text(l10n.migration_selectAll),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.s8),
            if (plans.isEmpty)
              TonalCard(
                child: Text(
                  l10n.migration_noDatabases,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              for (final plan in plans) ...[
                _DatabasePlanTile(
                  plan: plan,
                  selected: _selected.contains(plan.key),
                  enabled:
                      !_running &&
                      plan.canRunWith(options) &&
                      _results[plan.key] == null,
                  result: _results[plan.key],
                  failure: _failures[plan.key],
                  onChanged: (value) {
                    setState(() {
                      if (value) {
                        _selected.add(plan.key);
                      } else {
                        _selected.remove(plan.key);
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
                    if (_active != null)
                      Text(
                        _active!,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    if (_progress != null) ...[
                      const SizedBox(height: AppTokens.s4),
                      Text(
                        migrationStageLabel(l10n, _progress!.stage),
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

class _DatabasePlanTile extends StatelessWidget {
  const _DatabasePlanTile({
    required this.plan,
    required this.selected,
    required this.enabled,
    required this.onChanged,
    this.result,
    this.failure,
  });

  final DatabaseMigrationPlan plan;
  final bool selected;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final DatabaseMigrationResult? result;
  final String? failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return TonalCard(
      padding: const EdgeInsets.all(AppTokens.s12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Checkbox(
            value: selected,
            onChanged: enabled ? (value) => onChanged(value ?? false) : null,
          ),
          const SizedBox(width: AppTokens.s8),
          Icon(
            TablerIcons.database,
            size: AppTokens.iconLeading,
            color: scheme.primary,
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
                        plan.sourceName,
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
                  '${plan.sourceInstance.type} · ${plan.sourceInstance.database}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (plan.issues.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.s8),
                  for (final issue in plan.issues)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '• ${_databaseIssueLabel(l10n, issue)}',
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

String _databaseIssueLabel(AppLocalizations l10n, MigrationIssue issue) {
  return switch (issue.code) {
    'target_database_instance_missing' =>
      l10n.migration_issue_targetDatabaseInstanceMissing(issue.subject),
    'target_database_missing' =>
      l10n.migration_issue_targetDatabaseRecordMissingAdvanced(issue.subject),
    'target_database_conflict' => l10n.migration_issue_targetDatabaseConflict(
      issue.subject,
    ),
    'target_database_credentials_generated' =>
      l10n.migration_issue_targetDatabaseCredentialsGenerated,
    'redis_upload_unsupported' => l10n.migration_issue_redisUploadUnsupported,
    'database_type_unsupported' => l10n.migration_issue_databaseTypeUnsupported(
      issue.subject,
    ),
    _ => l10n.migration_issue_unknown,
  };
}
