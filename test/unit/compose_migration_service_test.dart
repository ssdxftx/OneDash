import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/dio_client.dart';
import 'package:onedash/data/services/compose_migration_service.dart';
import 'package:onedash/domain/entities/data_migration_plan.dart';

class _ComposeAdapter implements HttpClientAdapter {
  _ComposeAdapter({required this.composes, required this.containers});

  final List<Map<String, Object?>> composes;
  final List<Map<String, Object?>> containers;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final data = path.endsWith('/containers/compose/search')
        ? {'total': composes.length, 'items': composes}
        : {'total': containers.length, 'items': containers};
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

Map<String, Object?> _compose({
  String name = 'web',
  String path = '/opt/1panel/docker/compose/web',
  String configFile = '/opt/1panel/docker/compose/web/docker-compose.yml',
  List<Map<String, Object?>> containers = const [],
}) {
  return {
    'name': name,
    'createdAt': '',
    'createdBy': 'test',
    'containerCount': containers.length,
    'runningCount': 0,
    'configFile': configFile,
    'workdir': '',
    'path': path,
    'containers': containers,
  };
}

Map<String, Object?> _container({String name = 'web'}) {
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
    'isFromApp': false,
    'isFromCompose': false,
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

Future<ComposeMigrationPlan> _scan({
  required Map<String, Object?> source,
  List<Map<String, Object?>> targetComposes = const [],
  List<Map<String, Object?>> targetContainers = const [],
}) async {
  final service = ComposeMigrationService(
    sourceClient: _client(
      _ComposeAdapter(composes: [source], containers: const []),
    ),
    targetClient: _client(
      _ComposeAdapter(composes: targetComposes, containers: targetContainers),
    ),
    tempDir: Directory.systemTemp,
  );
  final plans = await service.scan();
  return plans.single;
}

void main() {
  test('Compose project scans as runnable when target is empty', () async {
    final plan = await _scan(source: _compose());
    expect(plan.canRun, isTrue);
    expect(plan.issues, isEmpty);
  });

  test('target Compose name conflict is blocking unless advanced', () async {
    final plan = await _scan(source: _compose(), targetComposes: [_compose()]);
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_name_conflict'),
      isTrue,
    );
    expect(
      plan.canRunWith(const ComposeMigrationOptions(allowNameConflict: true)),
      isTrue,
    );
  });

  test('source Compose path is required', () async {
    final plan = await _scan(
      source: _compose(path: '', configFile: ''),
    );
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'source_compose_path_missing'),
      isTrue,
    );
  });

  test('target container conflict is blocking', () async {
    final plan = await _scan(
      source: _compose(containers: [_composeContainer('web')]),
      targetContainers: [_container()],
    );
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_container_conflict'),
      isTrue,
    );
    expect(
      plan.canRunWith(const ComposeMigrationOptions(allowNameConflict: true)),
      isFalse,
    );
  });

  test(
    'target Compose containers are not treated as container conflicts',
    () async {
      final plan = await _scan(
        source: _compose(containers: [_composeContainer('web')]),
        targetComposes: [
          _compose(containers: [_composeContainer('web')]),
        ],
        targetContainers: [_container()],
      );
      expect(
        plan.issues.any((issue) => issue.code == 'target_container_conflict'),
        isFalse,
      );
      expect(
        plan.issues.any((issue) => issue.code == 'target_name_conflict'),
        isTrue,
      );
    },
  );

  test(
    'target Compose with a different path blocks advanced replacement',
    () async {
      final plan = await _scan(
        source: _compose(path: '/opt/source/web'),
        targetComposes: [_compose(path: '/opt/target/web')],
      );
      expect(
        plan.issues.any(
          (issue) => issue.code == 'target_compose_path_mismatch',
        ),
        isTrue,
      );
      expect(
        plan.canRunWith(const ComposeMigrationOptions(allowNameConflict: true)),
        isFalse,
      );
    },
  );
}

Map<String, Object?> _composeContainer(String name) => {
  'containerID': 'abc',
  'name': name,
  'createTime': '',
  'state': 'running',
  'ports': null,
};
