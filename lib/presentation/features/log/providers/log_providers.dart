import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../data/repositories_impl/log_repository_impl.dart';
import '../models/login_log_item.dart';
import '../models/operation_log_item.dart';
import '../models/ssh_log_item.dart';
import '../models/task_log_item.dart';

/// A log page together with the server-reported total, so the hub can decide
/// whether more entries are available without silently truncating at 50 rows.
class LogPage<T> {
  const LogPage({required this.items, required this.total});

  final List<T> items;
  final int total;

  bool get hasMore => items.length < total;
}

/// Number of newest entries requested for each log tab. Increasing this value
/// reloads page 1 with a larger window; the server keeps the same newest-first
/// ordering, so the list simply grows instead of mixing pages.
final logPageSizeProvider = StateProvider.autoDispose.family<int, String>(
  (ref, key) => 50,
);

final operationLogsProvider =
    FutureProvider.autoDispose<LogPage<OperationLogItem>>((ref) async {
      final repository = await ref.watch(logRepositoryProvider.future);
      final pageSize = ref.watch(logPageSizeProvider('operation'));
      final page = await repository.searchOperationLogs(
        page: 1,
        pageSize: pageSize,
        source: '',
        status: '',
        node: '',
        operation: '',
      );
      return LogPage(
        items: page.items.map(OperationLogItem.fromDto).toList(growable: false),
        total: page.total,
      );
    }, name: 'operationLogsProvider');

final loginLogsProvider = FutureProvider.autoDispose<LogPage<LoginLogItem>>((
  ref,
) async {
  final repository = await ref.watch(logRepositoryProvider.future);
  final pageSize = ref.watch(logPageSizeProvider('login'));
  final page = await repository.searchLoginLogs(
    page: 1,
    pageSize: pageSize,
    info: '',
    status: '',
  );
  return LogPage(
    items: page.items.map(LoginLogItem.fromDto).toList(growable: false),
    total: page.total,
  );
}, name: 'loginLogsProvider');

final sshLogsProvider = FutureProvider.autoDispose<LogPage<SshLogItem>>((
  ref,
) async {
  final repository = await ref.watch(logRepositoryProvider.future);
  final pageSize = ref.watch(logPageSizeProvider('ssh'));
  final page = await repository.searchSshLogs(
    page: 1,
    pageSize: pageSize,
    info: '',
    status: 'All',
  );
  return LogPage(
    items: page.items.map(SshLogItem.fromDto).toList(growable: false),
    total: page.total,
  );
}, name: 'sshLogsProvider');

final taskLogsProvider = FutureProvider.autoDispose<LogPage<TaskLogItem>>((
  ref,
) async {
  final repository = await ref.watch(logRepositoryProvider.future);
  final pageSize = ref.watch(logPageSizeProvider('task'));
  final page = await repository.searchTaskLogs(
    page: 1,
    pageSize: pageSize,
    status: '',
    type: '',
    taskID: '',
  );
  return LogPage(
    items: page.items.map(TaskLogItem.fromDto).toList(growable: false),
    total: page.total,
  );
}, name: 'taskLogsProvider');
