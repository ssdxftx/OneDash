import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/dio_client.dart';
import 'package:onedash/data/services/container_migration_service.dart';
import 'package:onedash/domain/entities/data_migration_plan.dart';

class _ContainerAdapter implements HttpClientAdapter {
  _ContainerAdapter({required this.kind, required this.items});

  final String kind;
  final List<Map<String, Object?>> items;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = {
      'total': kind == 'source' ? items.length : items.length,
      'items': items,
    };
    return ResponseBody.fromString(
      jsonEncode({'code': 200, 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> _container({
  String name = 'web',
  bool isFromApp = false,
  bool isFromCompose = false,
}) {
  return {
    'containerID': 'abc',
    'name': name,
    'imageID': 'image',
    'imageName': 'nginx:latest',
    'createTime': '',
    'state': 'running',
    'runTime': '',
    'network': ['bridge'],
    'ports': ['80:80'],
    'isFromApp': isFromApp,
    'isFromCompose': isFromCompose,
    'isPinned': false,
    'description': '',
  };
}

DioClient _client(HttpClientAdapter adapter) {
  final client = DioClient(
    baseUrl: 'http://127.0.0.1:1',
    apiKey: 'test',
    userAgent: 'test',
  );
  client.raw.httpClientAdapter = adapter;
  return client;
}

Future<ContainerMigrationPlan> _scan({
  required Map<String, Object?> source,
  List<Map<String, Object?>> target = const [],
}) async {
  final service = ContainerMigrationService(
    sourceClient: _client(_ContainerAdapter(kind: 'source', items: [source])),
    targetClient: _client(_ContainerAdapter(kind: 'target', items: target)),
    tempDir: Directory.systemTemp,
  );
  final plans = await service.scan();
  return plans.single;
}

void main() {
  test('standalone container scans as runnable when target is empty', () async {
    final plan = await _scan(source: _container());
    expect(plan.canRun, isTrue);
    expect(plan.issues, isEmpty);
  });

  test('target container name conflict is blocking unless advanced', () async {
    final plan = await _scan(source: _container(), target: [_container()]);
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_name_conflict'),
      isTrue,
    );
    expect(
      plan.canRunWith(const ContainerMigrationOptions(allowNameConflict: true)),
      isTrue,
    );
  });

  test('app container is blocking', () async {
    final plan = await _scan(source: _container(isFromApp: true));
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any(
        (issue) => issue.code == 'source_app_container_unsupported',
      ),
      isTrue,
    );
  });

  test('compose container is blocking', () async {
    final plan = await _scan(source: _container(isFromCompose: true));
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any(
        (issue) => issue.code == 'source_compose_container_unsupported',
      ),
      isTrue,
    );
  });

  test('target app container cannot be replaced in advanced mode', () async {
    final plan = await _scan(
      source: _container(),
      target: [_container(isFromApp: true)],
    );
    expect(
      plan.issues.any((issue) => issue.code == 'target_app_container_conflict'),
      isTrue,
    );
    expect(
      plan.canRunWith(const ContainerMigrationOptions(allowNameConflict: true)),
      isFalse,
    );
  });

  test(
    'target compose container cannot be replaced in advanced mode',
    () async {
      final plan = await _scan(
        source: _container(),
        target: [_container(isFromCompose: true)],
      );
      expect(
        plan.issues.any(
          (issue) => issue.code == 'target_compose_container_conflict',
        ),
        isTrue,
      );
      expect(
        plan.canRunWith(
          const ContainerMigrationOptions(allowNameConflict: true),
        ),
        isFalse,
      );
    },
  );
}
