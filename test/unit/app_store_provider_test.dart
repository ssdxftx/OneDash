import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/data/dto/app/app_installed_dto.dart';
import 'package:onedash/data/dto/app/app_installed_search_req.dart';
import 'package:onedash/data/dto/common/page_result.dart';
import 'package:onedash/data/repositories_impl/app_repository_impl.dart';
import 'package:onedash/domain/repositories/app_repository.dart';
import 'package:onedash/presentation/features/app_store/providers/app_store_provider.dart';

class _FakeAppRepository implements AppRepository {
  _FakeAppRepository({this.onSearchInstalled});

  final Future<PageResult<AppInstalledDto>> Function(
    AppInstalledSearchReq req,
  )?
  onSearchInstalled;

  @override
  Future<PageResult<AppInstalledDto>> searchInstalledApps(
    AppInstalledSearchReq req,
  ) =>
      onSearchInstalled?.call(req) ??
      Future.value(const PageResult<AppInstalledDto>(total: 0, items: []));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('stale loadMore does not append after a refresh', () async {
    final page2Started = Completer<void>();
    final page2 = Completer<PageResult<AppInstalledDto>>();
    var page1Calls = 0;
    final container = ProviderContainer(
      overrides: [
        appRepositoryProvider.overrideWith(
          (ref) async => _FakeAppRepository(
            onSearchInstalled: (req) {
              if (req.page == 1) {
                page1Calls++;
                return Future.value(
                  page1Calls == 1
                      ? PageResult(
                          total: 5,
                          items: [
                            _installed(1, 'old1'),
                            _installed(2, 'old2'),
                          ],
                        )
                      : PageResult(total: 1, items: [_installed(3, 'fresh')]),
                );
              }
              page2Started.complete();
              return page2.future;
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      installedAppsProvider,
      (_, _) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    await container.read(installedAppsProvider.future);
    final controller = container.read(installedAppsProvider.notifier);
    final loadMore = controller.loadMore();
    await page2Started.future;
    await controller.refresh();
    page2.complete(
      PageResult(
        total: 3,
        items: [_installed(4, 'stale'), _installed(5, 'stale2')],
      ),
    );
    await loadMore;

    expect(
      container.read(installedAppsProvider).requireValue.items.map((e) => e.name),
      ['fresh'],
    );
  });
}

AppInstalledDto _installed(int id, String name) => AppInstalledDto(
  id: id,
  name: name,
  appId: id,
  appDetailId: 100 + id,
  version: '1.0.0',
  status: 'running',
  message: '',
  httpPort: 8080,
  httpsPort: 443,
  path: '/opt/1panel/apps/$name',
  canUpdate: false,
  icon: '',
  appName: name,
  appKey: name,
  appType: 'app',
  createdAt: DateTime(2026),
  favorite: false,
  container: name,
  serviceName: name,
);
