import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/data/dto/common/page_result.dart';
import 'package:onedash/data/dto/log/operation_log_dto.dart';
import 'package:onedash/data/repositories_impl/log_repository_impl.dart';
import 'package:onedash/domain/repositories/log_repository.dart';
import 'package:onedash/presentation/features/log/providers/log_providers.dart';

class _FakeLogRepository implements LogRepository {
  int lastPageSize = 0;
  int calls = 0;

  @override
  Future<PageResult<OperationLogDto>> searchOperationLogs({
    int page = 1,
    int pageSize = 50,
    String source = '',
    String status = '',
    String node = '',
    String operation = '',
  }) async {
    calls++;
    lastPageSize = pageSize;
    final items = List<OperationLogDto>.generate(
      pageSize,
      (index) => OperationLogDto(
        id: index,
        source: 'test',
        status: 'success',
        createdAt: DateTime(2026, 1, 1),
      ),
    );
    return PageResult(total: 120, items: items);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'operation log hub requests a larger window when loading more',
    () async {
      final repository = _FakeLogRepository();
      final container = ProviderContainer(
        overrides: [
          logRepositoryProvider.overrideWith((ref) async => repository),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(operationLogsProvider, (_, _) {});
      addTearDown(subscription.close);

      final initial = await container.read(operationLogsProvider.future);
      expect(repository.lastPageSize, 50);
      expect(initial.items, hasLength(50));
      expect(initial.hasMore, isTrue);

      container.read(logPageSizeProvider('operation').notifier).state += 50;
      final expanded = await container.read(operationLogsProvider.future);
      expect(repository.lastPageSize, 100);
      expect(expanded.items, hasLength(100));
      expect(expanded.hasMore, isTrue);
    },
  );
}
