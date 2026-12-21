import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/network/dio_client_provider.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/services/container_migration_service.dart';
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

class ContainerMigrationPage extends ConsumerStatefulWidget {
  const ContainerMigrationPage({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<ContainerMigrationPage> createState() =>
      _ContainerMigrationPageState();
}

class _ContainerMigrationPageState
    extends ConsumerState<ContainerMigrationPage> {
  ContainerMigrationService? _service;
  List<ContainerMigrationPlan>? _plans;
  int? _targetId;
  final Set<String> _selected = <String>{};
  final Map<String, ContainerMigrationResult> _results = {};
  final Map<String, String> _failures = {};
  MigrationProgress? _progress;
  String? _active;
  bool _scanning = false;
  bool _running = false;
  bool _advanced = false;
  bool _stopSource = false;

  ContainerMigrationOptions get _options => ContainerMigrationOptions(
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
      final service = ContainerMigrationService(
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
              .map((plan) => plan.source.name),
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
        .where((plan) => _selected.contains(plan.source.name))
        .toList();
    if (selected.isEmpty) {
      AppToast.warning(
        context,
        AppLocalizations.of(context).migration_containerNoSelection,
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final message = [
      l10n.migration_containerConfirmBody,
      if (_advanced) l10n.migration_containerAdvancedConfirmBody,
      if (_stopSource) l10n.migration_containerConsistencyConfirmBody,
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
      final name = plan.source.name;
      setState(() => _active = name);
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
          _results[name] = result;
          _selected.remove(name);
        });
      } catch (error) {
        failures++;
        if (!mounted) return;
        setState(() => _failures[name] = error.toString());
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
        title: l10n.migration_containerTitle,
        subtitle: l10n.migration_containerSubtitle,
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
                          ? l10n.migration_scanningContainers
                          : l10n.migration_scanContainers,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_advanced),
                  subtitle: Text(l10n.migration_containerAdvancedHint),
                  value: _advanced,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() {
                          _advanced = value;
                          if (plans == null) return;
                          final nextOptions = _options;
                          _selected.removeWhere((key) {
                            final plan = plans
                                .where((item) => item.source.name == key)
                                .firstOrNull;
                            return plan == null ||
                                !plan.canRunWith(nextOptions);
                          });
                          if (value) {
                            _selected.addAll(
                              plans
                                  .where(
                                    (plan) =>
                                        plan.canRunWith(nextOptions) &&
                                        !plan.canRun,
                                  )
                                  .map((plan) => plan.source.name),
                            );
                          }
                        }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_consistency),
                  subtitle: Text(l10n.migration_containerConsistencyHint),
                  value: _stopSource,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() => _stopSource = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.s16),
          if (plans == null)
            TonalCard(
              child: Row(
                children: [
                  const Icon(TablerIcons.arrows_exchange),
                  const SizedBox(width: AppTokens.s12),
                  Expanded(
                    child: Text(
                      selectedTarget == null
                          ? l10n.migration_noTarget
                          : l10n.migration_scanContainers,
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
                                  .map((plan) => plan.source.name),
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
                  l10n.migration_noContainers,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              for (final plan in plans) ...[
                _ContainerPlanTile(
                  plan: plan,
                  selected: _selected.contains(plan.source.name),
                  enabled:
                      !_running &&
                      plan.canRunWith(options) &&
                      _results[plan.source.name] == null,
                  result: _results[plan.source.name],
                  failure: _failures[plan.source.name],
                  onChanged: (value) {
                    setState(() {
                      if (value) {
                        _selected.add(plan.source.name);
                      } else {
                        _selected.remove(plan.source.name);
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

class _ContainerPlanTile extends StatelessWidget {
  const _ContainerPlanTile({
    required this.plan,
    required this.selected,
    required this.enabled,
    required this.onChanged,
    this.result,
    this.failure,
  });

  final ContainerMigrationPlan plan;
  final bool selected;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final ContainerMigrationResult? result;
  final String? failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final source = plan.source;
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
            TablerIcons.box,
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
                        source.name,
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
                  '${source.imageName} · ${source.state}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (plan.issues.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.s8),
                  for (final issue in plan.issues)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '• ${_containerIssueLabel(l10n, issue)}',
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

String _containerIssueLabel(AppLocalizations l10n, MigrationIssue issue) {
  return switch (issue.code) {
    'target_name_conflict' => l10n.migration_issue_targetContainerNameConflict(
      issue.subject,
    ),
    'source_name_missing' => l10n.migration_issue_sourceNameMissing,
    'source_app_container_unsupported' =>
      l10n.migration_issue_sourceAppContainerUnsupported,
    'source_compose_container_unsupported' =>
      l10n.migration_issue_sourceComposeContainerUnsupported,
    'target_app_container_conflict' =>
      l10n.migration_issue_targetAppContainerConflict(issue.subject),
    'target_compose_container_conflict' =>
      l10n.migration_issue_targetComposeContainerConflict(issue.subject),
    _ => l10n.migration_issue_unknown,
  };
}
