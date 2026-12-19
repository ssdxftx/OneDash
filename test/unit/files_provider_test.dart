import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/data/dto/file/file_item_dto.dart';
import 'package:onedash/data/repositories_impl/file_repository_impl.dart';
import 'package:onedash/domain/repositories/file_repository.dart';
import 'package:onedash/presentation/features/files/providers/files_provider.dart';

class _FakeFileRepository implements FileRepository {
  final List<({String sortBy, int page})> searchCalls = [];

  @override
  Future<FileItemDto> searchFiles({
    required String path,
    bool expand = true,
    bool showHidden = true,
    int page = 1,
    int pageSize = 100,
    String search = '',
    bool containSub = false,
    String sortBy = 'name',
    String? sortOrder,
  }) async {
    searchCalls.add((sortBy: sortBy, page: page));
    return FileItemDto.fromJson({
      'path': path,
      'name': path,
      'isDir': true,
      'itemTotal': 2,
      'items': [
        {'path': '/a.txt', 'name': 'a.txt', 'size': 100, 'modTime': '1'},
        {'path': '/b.txt', 'name': 'b.txt', 'size': 900, 'modTime': '2'},
      ],
    });
  }

  @override
  Future<Map<String, String>> getFileRemarks(List<String> paths) async => {};

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('setSort reloads page 1 with the new backend sort', () async {
    final repository = _FakeFileRepository();
    final container = ProviderContainer(
      overrides: [fileRepositoryProvider.overrideWith((ref) async => repository)],
    );
    addTearDown(container.dispose);
    final provider = filesProvider('/');
    final subscription = container.listen(provider, (_, _) {}, fireImmediately: true);
    addTearDown(subscription.close);

    final initial = await container.read(provider.future);
    expect(initial.items.map((item) => item.name), ['a.txt', 'b.txt']);
    expect(repository.searchCalls, [(sortBy: 'name', page: 1)]);

    await container.read(provider.notifier).setSort('size');
    final sorted = container.read(provider).requireValue;
    expect(
      repository.searchCalls,
      [(sortBy: 'name', page: 1), (sortBy: 'size', page: 1)],
    );
    expect(sorted.items.map((item) => item.name), ['b.txt', 'a.txt']);
  });
}
