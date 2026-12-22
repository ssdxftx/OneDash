import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/network/network_exceptions.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/format_utils.dart';
import '../../../../data/dto/backup/backup_record_dto.dart';
import '../../../../data/dto/backup/backup_record_search_req.dart';
import '../../../../data/dto/common/page_result.dart';
import '../../../../data/repositories_impl/backup_repository_impl.dart';
import '../../../common/components/app_bar_large.dart';
import '../../../common/components/app_text_field.dart';
import '../../../common/components/simple_form_page.dart';
import '../../../common/components/app_toast.dart';
import '../../../common/components/bottom_sheet_surface.dart';
import '../../../common/components/segmented_tabs.dart';
import '../../../common/components/skeleton.dart';
import '../../../common/components/split_list_group.dart';
import '../../../common/components/status_dot.dart';
import '../../../common/components/task_progress_sheet.dart';
import '../../../common/components/tonal_card.dart';
import '../../../common/formatters/enum_labels.dart';
import '../../../common/states/async_state_view.dart';
import '../../../common/states/empty_state.dart';
import '../../../common/states/error_toast.dart';
import '../../../common/formatters/value_labels.dart';

const _databaseBackupTypes = [
  'mysql',
  'mariadb',
  'mysql-cluster',
  'postgresql',
  'postgresql-cluster',
  'mongodb',
  'redis',
  'redis-cluster',
];

bool _isRestorableRecordType(String type) {
  return type == 'app' ||
      type == 'container' ||
      type == 'website' ||
      type == 'compose' ||
      _databaseBackupTypes.contains(type);
}

final _backupRecordsProvider = AsyncNotifierProvider.autoDispose
    .family<BackupRecordsController, PageResult<BackupRecordDto>, String>(
      BackupRecordsController.new,
      name: 'backupRecordsProvider',
    );

class BackupRecordsController
    extends
        AutoDisposeFamilyAsyncNotifier<PageResult<BackupRecordDto>, String> {
  static const _pageSize = 50;

  int _page = 1;
  int _generation = 0;
  bool _loadingMore = false;
  bool _disposed = false;

  @override
  Future<PageResult<BackupRecordDto>> build(String type) async {
    _disposed = false;
    _page = 1;
    ref.onDispose(() => _disposed = true);
    return _fetch(type, 1);
  }

  Future<PageResult<BackupRecordDto>> _fetch(String type, int page) async {
    final repository = await ref.read(backupRepositoryProvider.future);
    if (type == 'database') {
      final pages = await Future.wait([
        for (final dbType in _databaseBackupTypes)
          repository.searchRecords(
            BackupRecordSearchReq(
              page: page,
              pageSize: _pageSize,
              type: dbType,
              name: '',
              detailName: '',
            ),
          ),
      ]);
      final items = pages.expand((page) => page.items).toList()
        ..sort(
          (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
            a.createdAt ?? DateTime(0),
          ),
        );
      return PageResult(
        total: pages.fold(0, (sum, page) => sum + page.total),
        items: items,
      );
    }
    return repository.searchRecords(
      BackupRecordSearchReq(
        page: page,
        pageSize: _pageSize,
        type: type,
        name: '',
        detailName: '',
      ),
    );
  }

  Future<void> refresh() async {
    _page = 1;
    final generation = ++_generation;
    state = const AsyncLoading<PageResult<BackupRecordDto>>().copyWithPrevious(
      state,
    );
    final result = await AsyncValue.guard(() => _fetch(arg, 1));
    if (!_disposed && generation == _generation) state = result;
  }

  Future<void> loadMore() async {
    final current = state.valueOrNull;
    if (current == null || _loadingMore) return;
    if (current.items.length >= current.total) return;
    final generation = _generation;
    _loadingMore = true;
    try {
      final next = await _fetch(arg, _page + 1);
      if (_disposed || generation != _generation) return;
      _page++;
      final latest = state.valueOrNull ?? current;
      final items = [...latest.items, ...next.items]
        ..sort(
          (a, b) => (b.createdAt ?? DateTime(0)).compareTo(
            a.createdAt ?? DateTime(0),
          ),
        );
      state = AsyncData(
        PageResult<BackupRecordDto>(total: next.total, items: items),
      );
    } catch (_) {
      if (!_disposed && generation == _generation) {
        state = AsyncData(current);
      }
    } finally {
      _loadingMore = false;
    }
  }
}

class BackupsPage extends ConsumerWidget {
  const BackupsPage({super.key, required this.serverId});

  final int serverId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBarLarge(
        title: l10n.backups_title,
        actions: [
          AppIconButton(
            icon: TablerIcons.refresh,
            tooltip: l10n.action_refresh,
            onPressed: () {
              for (final type in const [
                'app',
                'database',
                'website',
                'directory',
                'container',
                'compose',
              ]) {
                ref.invalidate(_backupRecordsProvider(type));
              }
            },
          ),
          AppIconButton(
            icon: TablerIcons.dots,
            tooltip: l10n.action_more,
            onPressed: () async {
              final value = await showSelectionMenu<String>(
                context,
                options: [
                  SelectionOption(
                    label: l10n.backups_accounts,
                    value: 'accounts',
                    icon: TablerIcons.cloud,
                  ),
                  SelectionOption(
                    label: l10n.backups_restoreFromFile,
                    value: 'restore',
                    icon: TablerIcons.restore,
                  ),
                  SelectionOption(
                    label: l10n.backups_calculateSizes,
                    value: 'sizes',
                    icon: TablerIcons.ruler_measure,
                  ),
                ],
              );
              if (!context.mounted) return;
              switch (value) {
                case 'accounts':
                  await context.push('/s/$serverId/more/backups/accounts');
                case 'restore':
                  await _restoreFromFile(context, ref);
                case 'sizes':
                  await _showSizes(context, ref);
              }
            },
          ),
          AppIconButton(
            icon: TablerIcons.plus,
            tooltip: l10n.backups_create,
            onPressed: () => _create(context, ref),
          ),
        ],
      ),
      body: SegmentedTabsView(
        labels: [
          l10n.backups_tabApps,
          l10n.backups_tabDatabases,
          l10n.backups_tabWebsites,
          l10n.backups_tabDirectories,
          l10n.containers_title,
          l10n.backups_tabCompose,
        ],
        children: const [
          _BackupTab(type: 'app'),
          _BackupTab(type: 'database'),
          _BackupTab(type: 'website'),
          _BackupTab(type: 'directory'),
          _BackupTab(type: 'container'),
          _BackupTab(type: 'compose'),
        ],
      ),
    );
  }
}

Future<void> _restoreFromFile(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final path = TextEditingController();
  final name = TextEditingController();
  final detail = TextEditingController();
  final secret = TextEditingController();
  String type = 'mysql';
  final saved = await pushFormPage<bool>(
    context,
    StatefulBuilder(
      builder: (pageContext, setState) => SimpleFormPage(
        title: l10n.backups_restoreFromFile,
        saveLabel: l10n.backups_confirmRestore,
        danger: true,
        onSave: () async => Navigator.of(pageContext).pop(true),
        children: [
          Text(
            l10n.backups_restoreFromFileHint,
            style: AppTextStyles.bodyS.copyWith(
              color: pageContext.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.s16),
          AppTextField(
            controller: path,
            label: l10n.backups_serverFilePath,
            hint: '/root/backup.tar.gz',
          ),
          const SizedBox(height: AppTokens.s12),
          DropdownButtonFormField<String>(
            initialValue: type,
            decoration: InputDecoration(labelText: l10n.backups_type),
            items: [
              const DropdownMenuItem(value: 'mysql', child: Text('MySQL')),
              const DropdownMenuItem(value: 'mariadb', child: Text('MariaDB')),
              const DropdownMenuItem(
                value: 'mysql-cluster',
                child: Text('MySQL Cluster'),
              ),
              const DropdownMenuItem(
                value: 'postgresql',
                child: Text('PostgreSQL'),
              ),
              const DropdownMenuItem(
                value: 'postgresql-cluster',
                child: Text('PostgreSQL Cluster'),
              ),
              const DropdownMenuItem(value: 'mongodb', child: Text('MongoDB')),
              DropdownMenuItem(value: 'app', child: Text(l10n.backups_tabApps)),
              DropdownMenuItem(
                value: 'website',
                child: Text(l10n.backups_tabWebsites),
              ),
              DropdownMenuItem(
                value: 'container',
                child: Text(l10n.containers_title),
              ),
              DropdownMenuItem(
                value: 'compose',
                child: Text(l10n.backups_tabCompose),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => type = value);
            },
          ),
          const SizedBox(height: AppTokens.s12),
          AppTextField(controller: name, label: l10n.backups_resourceName),
          const SizedBox(height: AppTokens.s12),
          AppTextField(controller: detail, label: l10n.backups_detailName),
          const SizedBox(height: AppTokens.s12),
          AppTextField(
            controller: secret,
            label: l10n.backups_restoreSecret,
            obscure: true,
          ),
        ],
      ),
    ),
  );
  final filePath = path.text.trim();
  final resource = name.text.trim();
  final detailName = detail.text.trim();
  final secretValue = secret.text.trim();
  path.dispose();
  name.dispose();
  detail.dispose();
  secret.dispose();
  if (saved != true || !context.mounted || filePath.isEmpty) return;
  try {
    final repository = await ref.read(backupRepositoryProvider.future);
    const targetDir = '/opt/1panel/backup';
    await repository.uploadForRecover(filePath: filePath, targetDir: targetDir);
    final fileName = filePath.split('/').last;
    await repository.recoverByUpload(
      downloadAccountID: 1,
      type: type,
      name: resource.isEmpty ? fileName : resource,
      detailName: detailName,
      file: fileName,
      secret: secretValue,
      taskID: const Uuid().v4(),
    );
    if (!context.mounted) return;
    AppToast.success(context, l10n.backups_restoreSubmitted);
  } catch (error) {
    if (!context.mounted) return;
    showErrorToast(context, error);
  }
}

Future<void> _showSizes(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  try {
    final repository = await ref.read(backupRepositoryProvider.future);
    final types = <String>[
      'app',
      'website',
      'directory',
      'container',
      'compose',
      ..._databaseBackupTypes,
    ];
    final results = await Future.wait([
      for (final type in types)
        repository.recordSizes(
          BackupRecordSearchReq(
            page: 1,
            pageSize: 1000,
            type: type,
            name: '',
            detailName: '',
          ),
        ),
    ]);
    var total = 0;
    var count = 0;
    for (final sizes in results) {
      count += sizes.length;
      for (final item in sizes) {
        total += item.size;
      }
    }
    if (!context.mounted) return;
    await showAppSheet<void>(
      context: context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.backups_calculateSizes, style: AppTextStyles.titleL),
          const SizedBox(height: AppTokens.s16),
          SplitListGroup(
            children: [
              SplitListTile(title: l10n.backups_recordCount, value: '$count'),
              SplitListTile(
                title: l10n.backups_totalSize,
                value: formatBytes(total),
              ),
            ],
          ),
        ],
      ),
    );
  } catch (error) {
    if (!context.mounted) return;
    showErrorToast(context, error);
  }
}

Future<void> _create(BuildContext context, WidgetRef ref) async {
  final l10n = AppLocalizations.of(context);
  final name = TextEditingController();
  final detail = TextEditingController();
  final secret = TextEditingController();
  final description = TextEditingController();
  String type = 'mysql';
  bool stopBefore = false;
  final confirmed = await pushFormPage<bool>(
    context,
    StatefulBuilder(
      builder: (pageContext, setState) => SimpleFormPage(
        title: l10n.backups_create,
        saveLabel: l10n.backups_startBackup,
        onSave: () async => Navigator.of(pageContext).pop(true),
        children: [
          DropdownButtonFormField<String>(
            initialValue: type,
            decoration: InputDecoration(labelText: l10n.backups_type),
            items: [
              DropdownMenuItem(value: 'app', child: Text(l10n.backups_tabApps)),
              const DropdownMenuItem(value: 'mysql', child: Text('MySQL')),
              const DropdownMenuItem(value: 'mariadb', child: Text('MariaDB')),
              const DropdownMenuItem(
                value: 'mysql-cluster',
                child: Text('MySQL Cluster'),
              ),
              const DropdownMenuItem(
                value: 'postgresql',
                child: Text('PostgreSQL'),
              ),
              const DropdownMenuItem(
                value: 'postgresql-cluster',
                child: Text('PostgreSQL Cluster'),
              ),
              const DropdownMenuItem(value: 'mongodb', child: Text('MongoDB')),
              const DropdownMenuItem(value: 'redis', child: Text('Redis')),
              const DropdownMenuItem(
                value: 'redis-cluster',
                child: Text('Redis Cluster'),
              ),
              DropdownMenuItem(
                value: 'website',
                child: Text(l10n.backups_tabWebsites),
              ),
              DropdownMenuItem(
                value: 'container',
                child: Text(l10n.containers_title),
              ),
              DropdownMenuItem(
                value: 'compose',
                child: Text(l10n.backups_tabCompose),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => type = value);
            },
          ),
          const SizedBox(height: AppTokens.s12),
          AppTextField(
            controller: name,
            label: l10n.backups_resourceName,
            hint: type == 'app' ? 'app-key' : 'instance or container',
          ),
          const SizedBox(height: AppTokens.s12),
          AppTextField(
            controller: detail,
            label: l10n.backups_detailName,
            hint: type == 'app'
                ? 'install-name'
                : type == 'website'
                ? 'site-alias'
                : 'database-name',
          ),
          if (type == 'mysql' ||
              type == 'mariadb' ||
              type == 'mysql-cluster' ||
              type == 'postgresql' ||
              type == 'postgresql-cluster' ||
              type == 'mongodb' ||
              type == 'redis' ||
              type == 'redis-cluster' ||
              type == 'compose') ...[
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: secret,
              label: l10n.backups_dbPassword,
              obscure: true,
            ),
          ],
          const SizedBox(height: AppTokens.s12),
          AppTextField(
            controller: description,
            label: l10n.backups_description,
          ),
          if (type == 'container' || type == 'compose')
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.backups_stopBefore),
              value: stopBefore,
              onChanged: (value) => setState(() => stopBefore = value),
            ),
        ],
      ),
    ),
  );
  final resource = name.text.trim();
  final detailName = detail.text.trim();
  final dbSecret = secret.text.trim();
  final note = description.text.trim();
  name.dispose();
  detail.dispose();
  secret.dispose();
  description.dispose();
  if (confirmed != true || !context.mounted) return;
  if (resource.isEmpty) return;
  final repository = await ref.read(backupRepositoryProvider.future);
  if (!context.mounted) return;
  final taskID = const Uuid().v4();
  final success = await TaskProgressSheet.run(
    context,
    title: l10n.backups_create,
    task: (controller) async {
      switch (type) {
        case 'app':
          await repository.backupApp(
            name: resource,
            detailName: detailName,
            secret: dbSecret,
            taskID: taskID,
            description: note,
          );
        case 'mysql':
        case 'mariadb':
        case 'mysql-cluster':
        case 'postgresql':
        case 'postgresql-cluster':
        case 'mongodb':
        case 'redis':
        case 'redis-cluster':
          await repository.backupDatabase(
            type: type,
            name: resource,
            detailName: detailName,
            secret: dbSecret,
            taskID: taskID,
            description: note,
          );
        case 'website':
          await repository.backupDatabase(
            type: 'website',
            name: detailName.isEmpty ? resource : detailName,
            detailName: detailName.isEmpty ? resource : detailName,
            secret: dbSecret,
            taskID: taskID,
            description: note,
          );
        case 'container':
          await repository.backupContainer(
            name: resource,
            detailName: detailName,
            secret: dbSecret,
            taskID: taskID,
            description: note,
            stopBefore: stopBefore,
          );
        case 'compose':
          await repository.backupCompose(
            name: resource,
            secret: dbSecret,
            taskID: taskID,
            description: note,
            stopBefore: stopBefore,
          );
      }
      for (var attempt = 0; attempt < 300; attempt++) {
        final log = await repository.readTaskLog(taskID, latest: true);
        if (log.lines.isNotEmpty) controller.log(log.lines.last);
        final status = log.taskStatus.toLowerCase();
        if (status == 'success') return;
        if (status == 'failed' || status == 'error' || status == 'canceled') {
          throw Exception(log.lines.isEmpty ? 'Task failed' : log.lines.last);
        }
        await Future<void>.delayed(const Duration(seconds: 2));
      }
      throw const TaskFailedException(subject: 'Backup task', timedOut: true);
    },
  );
  if (!success || !context.mounted) return;
  AppToast.success(context, l10n.action_done);
  ref.invalidate(_backupRecordsProvider(type));
}

class _BackupTab extends ConsumerWidget {
  const _BackupTab({required this.type});

  final String type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final records = ref.watch(_backupRecordsProvider(type));
    return AsyncStateView(
      value: records,
      onRetry: () => ref.read(_backupRecordsProvider(type).notifier).refresh(),
      loading: const SkeletonList(itemCount: 8),
      isEmpty: (data) => data.items.isEmpty,
      empty: EmptyState(
        icon: TablerIcons.cloud_upload,
        title: l10n.backups_empty_title,
        message: l10n.backups_empty_message,
        actionLabel: l10n.backups_create,
        onAction: () => _create(context, ref),
      ),
      builder: (data) => RefreshIndicator(
        onRefresh: () =>
            ref.read(_backupRecordsProvider(type).notifier).refresh(),
        child: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.metrics.extentAfter < 400) {
              ref.read(_backupRecordsProvider(type).notifier).loadMore();
            }
            return false;
          },
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(context.pagePadding),
            itemCount: data.items.length,
            itemBuilder: (context, index) {
              final record = data.items[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.s12),
                child: TonalCard(
                  onTap: () => _showActions(context, ref, record),
                  onLongPress: () => _showActions(context, ref, record),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          StatusDot(status: record.status.toLowerCase()),
                          const SizedBox(width: AppTokens.s8),
                          Expanded(
                            child: Text(
                              record.fileName.trim().isEmpty
                                  ? l10n.backups_recordUntitled
                                  : record.fileName,
                              style: AppTextStyles.titleS,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            record.size > 0
                                ? formatBytes(record.size)
                                : l10n.common_unknown,
                            style: AppTextStyles.caption,
                          ),
                          Icon(
                            TablerIcons.chevron_right,
                            size: AppTokens.iconList,
                            color: context.scheme.onSurfaceVariant,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTokens.s4),
                      Text(
                        record.filePath,
                        style: AppTextStyles.monoSmall.copyWith(
                          color: context.scheme.onSurfaceVariant,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppTokens.s8),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              '${taskStatusLabel(record.status, l10n)} · '
                              '${record.accountName}',
                              style: AppTextStyles.caption.copyWith(
                                color: context.scheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          Text(
                            record.createdAt == null
                                ? displayValue(context, null)
                                : formatListTime(record.createdAt, l10n),
                            style: AppTextStyles.caption.copyWith(
                              color: context.scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _editRecordDescription(
    BuildContext context,
    WidgetRef ref,
    BackupRecordDto record,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: record.description);
    final saved = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.backups_editDescription,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            AppTextField(
              controller: controller,
              label: l10n.backups_description,
            ),
          ],
        ),
      ),
    );
    final description = controller.text.trim();
    controller.dispose();
    if (saved != true || !context.mounted) return;
    try {
      final repository = await ref.read(backupRepositoryProvider.future);
      await repository.updateRecordDescription(
        id: record.id,
        description: description,
      );
      if (!context.mounted) return;
      AppToast.success(context, l10n.action_done);
      ref.invalidate(_backupRecordsProvider(type));
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }

  Future<void> _showActions(
    BuildContext context,
    WidgetRef ref,
    BackupRecordDto record,
  ) async {
    final l10n = AppLocalizations.of(context);
    final recordType = (record.type.isEmpty ? type : record.type).toLowerCase();
    await showAppSheet<void>(
      context: context,
      builder: (sheetContext) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(record.fileName, style: AppTextStyles.titleL),
          const SizedBox(height: AppTokens.s4),
          Text(
            record.filePath,
            style: AppTextStyles.mono.copyWith(
              color: context.scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppTokens.s16),
          SplitListGroup(
            children: [
              SplitListTile(
                leading: const Icon(TablerIcons.download),
                title: l10n.backups_downloadUrl,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  try {
                    final repository = await ref.read(
                      backupRepositoryProvider.future,
                    );
                    final url = await repository.downloadRecord(
                      downloadAccountID: record.downloadAccountID,
                      fileDir: record.fileDir,
                      fileName: record.fileName,
                    );
                    await Clipboard.setData(ClipboardData(text: url));
                    if (!context.mounted) return;
                    AppToast.success(context, url);
                  } catch (error) {
                    if (!context.mounted) return;
                    showErrorToast(context, error);
                  }
                },
              ),
              if (_isRestorableRecordType(recordType))
                SplitListTile(
                  leading: const Icon(TablerIcons.restore),
                  title: l10n.backups_restoreThis,
                  danger: true,
                  onTap: () {
                    Navigator.of(sheetContext).pop();
                    _restore(context, ref, record);
                  },
                ),
              SplitListTile(
                leading: const Icon(TablerIcons.edit),
                title: l10n.backups_editDescription,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _editRecordDescription(context, ref, record);
                },
              ),
              SplitListTile(
                leading: const Icon(TablerIcons.file_stack),
                title: l10n.backups_snapshotFiles,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  try {
                    final repository = await ref.read(
                      backupRepositoryProvider.future,
                    );
                    final files = await repository.searchRecordFiles(record.id);
                    if (!context.mounted) return;
                    await showAppSheet<void>(
                      context: context,
                      builder: (filesContext) => Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.backups_snapshotFiles,
                            style: AppTextStyles.titleL,
                          ),
                          const SizedBox(height: AppTokens.s12),
                          if (files.isEmpty)
                            EmptyState(
                              icon: TablerIcons.file_stack,
                              title: l10n.backups_noSnapshotFiles,
                              compact: true,
                            )
                          else
                            Flexible(
                              child: ListView(
                                shrinkWrap: true,
                                children: [
                                  for (final file in files)
                                    SplitListTile(
                                      leading: const Icon(TablerIcons.file),
                                      title: file,
                                    ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                  } catch (error) {
                    if (!context.mounted) return;
                    showErrorToast(context, error);
                  }
                },
              ),
              SplitListTile(
                leading: const Icon(TablerIcons.trash),
                title: l10n.action_delete,
                danger: true,
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  final confirmed = await showConfirmSheet(
                    context,
                    title: l10n.action_delete,
                    message: record.fileName,
                    confirmLabel: l10n.action_delete,
                  );
                  if (!confirmed) return;
                  try {
                    final repository = await ref.read(
                      backupRepositoryProvider.future,
                    );
                    await repository.deleteRecords([record.id]);
                    if (!context.mounted) return;
                    AppToast.success(context, l10n.action_done);
                    ref.invalidate(_backupRecordsProvider(type));
                  } catch (error) {
                    if (!context.mounted) return;
                    showErrorToast(context, error);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: AppTokens.s8),
        ],
      ),
    );
  }

  Future<void> _restore(
    BuildContext context,
    WidgetRef ref,
    BackupRecordDto record,
  ) async {
    final l10n = AppLocalizations.of(context);
    final recordType = (record.type.isEmpty ? type : record.type).toLowerCase();
    final isApp = recordType == 'app';
    final isContainer = recordType == 'container';
    final isWebsite = recordType == 'website';
    final isCompose = recordType == 'compose';
    final isDatabase = _databaseBackupTypes.contains(recordType);
    final nameController = TextEditingController(text: record.name);
    final detailController = TextEditingController(text: record.detailName);
    final secretController = TextEditingController();
    final confirmed = await pushFormPage<bool>(
      context,
      Builder(
        builder: (pageContext) => SimpleFormPage(
          title: l10n.backups_restoreTitle,
          subtitle: record.fileName,
          saveLabel: l10n.backups_confirmRestore,
          danger: true,
          onSave: () async => Navigator.of(pageContext).pop(true),
          children: [
            if (isWebsite) ...[
              Text(
                l10n.backups_restoreWebsiteHint,
                style: AppTextStyles.bodyS.copyWith(
                  color: pageContext.scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTokens.s12),
            ],
            if (isCompose) ...[
              Text(
                l10n.backups_restoreComposeHint,
                style: AppTextStyles.bodyS.copyWith(
                  color: pageContext.scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppTokens.s12),
            ],
            AppTextField(
              controller: nameController,
              label: l10n.backups_resourceName,
              hint: isApp
                  ? l10n.backups_appNameHint
                  : isContainer
                  ? l10n.backups_containerHint
                  : isWebsite
                  ? 'site-alias'
                  : isCompose
                  ? l10n.backups_composeNameHint
                  : l10n.backups_databaseNameHint,
            ),
            if (isApp || isDatabase) ...[
              const SizedBox(height: AppTokens.s12),
              AppTextField(
                controller: detailController,
                label: l10n.backups_detailName,
                hint: isApp
                    ? l10n.backups_appDetailHint
                    : l10n.backups_databaseInstanceHint,
              ),
            ],
            const SizedBox(height: AppTokens.s12),
            AppTextField(
              controller: secretController,
              label: l10n.backups_restoreSecret,
              obscure: true,
            ),
          ],
        ),
      ),
    );
    if (confirmed != true) {
      nameController.dispose();
      detailController.dispose();
      secretController.dispose();
      return;
    }
    final name = nameController.text.trim();
    final detail = detailController.text.trim();
    final secret = secretController.text.trim();
    nameController.dispose();
    detailController.dispose();
    secretController.dispose();
    if (!context.mounted) return;
    if (name.isEmpty ||
        secret.isEmpty ||
        ((isApp || isDatabase) && detail.isEmpty)) {
      AppToast.error(context, l10n.backups_restoreParamsRequired);
      return;
    }
    final effectiveDetail = isApp || isDatabase
        ? detail
        : isWebsite
        ? name
        : detail.isEmpty
        ? name
        : detail;
    try {
      final repository = await ref.read(backupRepositoryProvider.future);
      if (isContainer) {
        await repository.recoverContainer(
          downloadAccountID: record.downloadAccountID,
          name: name,
          detailName: effectiveDetail,
          file: record.filePath,
          secret: secret,
          taskID: const Uuid().v4(),
          backupRecordID: record.id,
          timeout: 600,
        );
      } else if (isApp) {
        await repository.recoverApp(
          downloadAccountID: record.downloadAccountID,
          name: name,
          detailName: effectiveDetail,
          file: record.filePath,
          secret: secret,
          taskID: const Uuid().v4(),
          backupRecordID: record.id,
        );
      } else {
        await repository.recoverDatabase(
          downloadAccountID: record.downloadAccountID,
          type: recordType,
          name: name,
          detailName: effectiveDetail,
          file: record.filePath,
          secret: secret,
          taskID: const Uuid().v4(),
          backupRecordID: record.id,
          timeout: 600,
        );
      }
      if (!context.mounted) return;
      AppToast.success(context, l10n.backups_restoreSubmitted);
      ref.invalidate(_backupRecordsProvider(type));
    } catch (error) {
      if (!context.mounted) return;
      showErrorToast(context, error);
    }
  }
}
