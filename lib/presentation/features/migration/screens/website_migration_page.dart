import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/network/dio_client_provider.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../data/services/website_migration_service.dart';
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

class WebsiteMigrationPage extends ConsumerStatefulWidget {
  const WebsiteMigrationPage({super.key, required this.serverId});

  final int serverId;

  @override
  ConsumerState<WebsiteMigrationPage> createState() =>
      _WebsiteMigrationPageState();
}

class _WebsiteMigrationPageState extends ConsumerState<WebsiteMigrationPage> {
  WebsiteMigrationService? _service;
  List<WebsiteMigrationPlan>? _plans;
  int? _targetId;
  final Set<String> _selected = <String>{};
  final Map<String, WebsiteMigrationResult> _results = {};
  final Map<String, String> _failures = {};
  MigrationProgress? _progress;
  String? _active;
  bool _scanning = false;
  bool _running = false;
  bool _advanced = false;
  bool _allowSslDowngrade = false;
  bool _stopSource = false;

  WebsiteMigrationOptions get _options => WebsiteMigrationOptions(
    allowNameConflict: _advanced,
    allowSslDowngrade: _allowSslDowngrade,
    stopSourceForBackup: _stopSource,
    allowCreateTargetDependencies: _advanced,
    allowCreateTargetDatabase: _advanced,
    allowDatabaseOverwrite: _advanced,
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
      final service = WebsiteMigrationService(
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
          plans.where((plan) => plan.canRunWith(_options)).map(_alias),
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
        .where((plan) => _selected.contains(_alias(plan)))
        .toList();
    if (selected.isEmpty) {
      AppToast.warning(
        context,
        AppLocalizations.of(context).migration_websiteNoSelection,
      );
      return;
    }
    final l10n = AppLocalizations.of(context);
    final message = [
      l10n.migration_websiteConfirmBody,
      if (_advanced) l10n.migration_websiteAdvancedConfirmBody,
      if (_allowSslDowngrade) l10n.migration_websiteSslDowngradeConfirmBody,
      if (_stopSource) l10n.migration_websiteConsistencyConfirmBody,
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
      final key = _alias(plan);
      setState(() => _active = key);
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
          _results[key] = result;
          _selected.remove(key);
        });
      } catch (error) {
        failures++;
        if (!mounted) return;
        setState(() => _failures[key] = error.toString());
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
        title: l10n.migration_websiteTitle,
        subtitle: l10n.migration_websiteSubtitle,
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
                          ? l10n.migration_scanningWebsites
                          : l10n.migration_scanWebsites,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_advanced),
                  subtitle: Text(l10n.migration_websiteAdvancedHint),
                  value: _advanced,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() {
                          _advanced = value;
                          if (plans == null) return;
                          final nextOptions = _options;
                          _selected.removeWhere((key) {
                            final plan = plans
                                .where((item) => _alias(item) == key)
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
                                  .map(_alias),
                            );
                          }
                        }),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_consistency),
                  subtitle: Text(l10n.migration_websiteConsistencyHint),
                  value: _stopSource,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() => _stopSource = value),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.migration_websiteSslDowngrade),
                  subtitle: Text(l10n.migration_websiteSslDowngradeHint),
                  value: _allowSslDowngrade,
                  onChanged: _scanning || _running
                      ? null
                      : (value) => setState(() {
                          _allowSslDowngrade = value;
                          if (plans == null) return;
                          final nextOptions = _options;
                          _selected.removeWhere((key) {
                            final plan = plans
                                .where((item) => _alias(item) == key)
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
                                  .map(_alias),
                            );
                          }
                        }),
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
                          : l10n.migration_scanWebsites,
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
                                  .map(_alias),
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
                  l10n.migration_noWebsites,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              for (final plan in plans) ...[
                _WebsitePlanTile(
                  plan: plan,
                  selected: _selected.contains(_alias(plan)),
                  enabled:
                      !_running &&
                      plan.canRunWith(options) &&
                      _results[_alias(plan)] == null,
                  result: _results[_alias(plan)],
                  failure: _failures[_alias(plan)],
                  onChanged: (value) {
                    setState(() {
                      if (value) {
                        _selected.add(_alias(plan));
                      } else {
                        _selected.remove(_alias(plan));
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

  String _alias(WebsiteMigrationPlan plan) {
    return plan.source.alias.isNotEmpty
        ? plan.source.alias
        : plan.source.primaryDomain;
  }

  String _serverName(List<Server> servers, int id) {
    for (final server in servers) {
      if (server.id == id) return server.displayName;
    }
    return '#$id';
  }
}

class _WebsitePlanTile extends StatelessWidget {
  const _WebsitePlanTile({
    required this.plan,
    required this.selected,
    required this.enabled,
    required this.onChanged,
    this.result,
    this.failure,
  });

  final WebsiteMigrationPlan plan;
  final bool selected;
  final bool enabled;
  final ValueChanged<bool> onChanged;
  final WebsiteMigrationResult? result;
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
            TablerIcons.world,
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
                        source.alias.isNotEmpty
                            ? source.alias
                            : source.primaryDomain,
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
                  '${source.type} · ${source.status}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                if (plan.targetWebsite != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      l10n.migration_issue_targetWebsiteNameConflict(
                        source.alias.isNotEmpty
                            ? source.alias
                            : source.primaryDomain,
                      ),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.error,
                      ),
                    ),
                  ),
                if (plan.issues.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.s8),
                  for (final issue in plan.issues)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        '• ${_websiteIssueLabel(l10n, issue)}',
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

String _websiteIssueLabel(AppLocalizations l10n, MigrationIssue issue) {
  return switch (issue.code) {
    'target_name_conflict' => l10n.migration_issue_targetWebsiteNameConflict(
      issue.subject,
    ),
    'target_app_missing' => l10n.migration_issue_targetAppMissing(
      issue.subject,
    ),
    'target_runtime_missing' => l10n.migration_issue_targetRuntimeMissing(
      issue.subject,
    ),
    'target_database_missing' => l10n.migration_issue_targetDatabaseMissing(
      issue.subject,
    ),
    'source_alias_missing' => l10n.migration_issue_sourceAliasMissing,
    'source_detail_unavailable' => l10n.migration_issue_sourceDetailUnavailable,
    'source_app_unknown' => l10n.migration_issue_sourceAppUnknown,
    'source_runtime_unknown' => l10n.migration_issue_sourceRuntimeUnknown,
    'target_group_missing' => l10n.migration_issue_targetGroupMissing,
    'source_parent_website_missing' =>
      l10n.migration_issue_sourceParentWebsiteMissing,
    'target_parent_website_missing' =>
      l10n.migration_issue_targetParentWebsiteMissing(issue.subject),
    'source_proxy_missing' => l10n.migration_issue_sourceProxyMissing,
    'source_stream_ports_missing' =>
      l10n.migration_issue_sourceStreamPortsMissing,
    'source_stream_name_missing' =>
      l10n.migration_issue_sourceStreamNameMissing,
    'website_type_unsupported' => l10n.migration_issue_websiteTypeUnsupported(
      issue.subject,
    ),
    'website_deployment_unsupported' =>
      l10n.migration_issue_websiteDeploymentUnsupported,
    'website_runtime_unsupported' =>
      l10n.migration_issue_websiteRuntimeUnsupported,
    'website_database_unsupported' =>
      l10n.migration_issue_websiteDatabaseUnsupported,
    'target_database_record_missing' =>
      l10n.migration_issue_targetDatabaseRecordMissing(issue.subject),
    'target_database_conflict' =>
      l10n.migration_issue_targetDatabaseConflict(issue.subject),
    'target_database_check_failed' =>
      l10n.migration_issue_targetDatabaseCheckFailed(issue.subject),
    'target_database_instance_missing' =>
      l10n.migration_issue_targetDatabaseInstanceMissing(issue.subject),
    'website_ssl_unsupported' => l10n.migration_issue_websiteSslUnsupported,
    _ => l10n.migration_issue_unknown,
  };
}
