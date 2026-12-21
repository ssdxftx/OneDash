import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/dio_client.dart';
import 'package:onedash/data/services/app_migration_service.dart';
import 'package:onedash/domain/entities/app_migration_plan.dart';

class _MapAdapter implements HttpClientAdapter {
  _MapAdapter(this.responses);

  final Map<String, Object?> responses;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final data = responses[options.path];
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

class _MigrationAdapter implements HttpClientAdapter {
  _MigrationAdapter(
    this.kind, {
    this.sourceApps,
    this.sourceEnv,
    this.sourceParams,
    this.targetFormFields,
  });

  final String kind;
  final List<Map<String, Object?>>? sourceApps;
  final Map<String, String>? sourceEnv;
  final List<Map<String, Object?>>? sourceParams;
  final List<Map<String, Object?>>? targetFormFields;
  final List<String> paths = [];
  final List<RequestOptions> requests = [];
  int _targetSearchCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    paths.add(path);
    requests.add(options);
    if (path == '/api/v2/files/download') {
      return ResponseBody.fromBytes(
        Uint8List.fromList([1, 2, 3, 4]),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    final data = kind == 'source' ? _sourceData(path) : _targetData(path);
    return ResponseBody.fromString(
      jsonEncode({'code': 200, 'data': data}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  Object? _sourceData(String path) {
    return switch (path) {
      '/api/v2/apps/installed/search' => {
        'total': sourceApps?.length ?? 1,
        'items':
            sourceApps ??
            [
              {
                'id': 1,
                'name': 'wordpress',
                'appKey': 'wordpress',
                'version': '1.0',
                'status': 'Running',
                'appType': 'website',
                'httpPort': 8080,
                'linkDB': true,
              },
            ],
      },
      '/api/v2/apps/installed/info/1' => {
        'id': 1,
        'name': 'wordpress',
        'version': '1.0',
        'status': 'Running',
        'message': '',
        'httpPort': 8080,
        'container': 'wordpress',
        'composePath': '',
        'appKey': 'wordpress',
        'env': sourceEnv ?? {'DB_NAME': 'wp'},
      },
      '/api/v2/apps/installed/params/1' => {
        'params':
            sourceParams ??
            [
              {'key': 'DB_NAME', 'value': 'wp'},
            ],
        'dockerCompose': '',
        'containerName': 'wordpress',
        'allowPort': true,
        'restartPolicy': 'always',
        'cpuQuota': 0,
        'memoryLimit': 0,
        'memoryUnit': 'MB',
        'editCompose': false,
      },
      '/api/v2/backups/backup' => {
        'id': 11,
        'status': 'Success',
        'fileDir': 'app/wordpress',
        'fileName': 'wordpress.tar.gz',
        'downloadAccountID': 1,
      },
      '/api/v2/backups/record/download' =>
        '/tmp/source-backups/app/wordpress/wordpress.tar.gz',
      _ => <String, Object?>{},
    };
  }

  Object? _targetData(String path) {
    if (path == '/api/v2/apps/installed/search') {
      _targetSearchCalls++;
      return {
        'total': _targetSearchCalls == 1 ? 0 : 1,
        'items': _targetSearchCalls == 1
            ? const []
            : [
                {
                  'id': 2,
                  'name': 'wordpress',
                  'appKey': 'wordpress',
                  'version': '1.0',
                  'status': 'Running',
                  'appType': 'website',
                  'httpPort': 8080,
                },
              ],
      };
    }
    return switch (path) {
      '/api/v2/apps/wordpress' => {
        'id': 7,
        'name': 'WordPress',
        'key': 'wordpress',
        'versions': ['1.0'],
        'type': 'website',
        'resource': '',
      },
      '/api/v2/apps/detail/7/1.0/app' => {
        'id': 7,
        'appId': 7,
        'version': '1.0',
        'dockerCompose': 'services: {}',
        'params': {
          'formFields':
              targetFormFields ??
              [
                {
                  'envKey': 'DB_NAME',
                  'default': '',
                  'required': true,
                  'type': 'text',
                  'edit': true,
                  'labelZh': 'DB',
                  'labelEn': 'DB',
                },
              ],
        },
      },
      '/api/v2/apps/installed/info/2' => {
        'id': 2,
        'name': 'wordpress',
        'version': '1.0',
        'status': 'Running',
        'message': '',
        'httpPort': 8080,
        'container': 'wordpress',
        'composePath': '',
        'appKey': 'wordpress',
      },
      '/api/v2/backups/local' => '/tmp/target-backups',
      '/api/v2/logs/tasks/read' => {
        'end': true,
        'path': '',
        'total': 0,
        'taskStatus': 'Success',
        'lines': <String>[],
        'scope': '',
        'totalLines': 0,
      },
      _ => <String, Object?>{},
    };
  }

  @override
  void close({bool force = false}) {}
}

class _DatabaseTargetAdapter extends _MigrationAdapter {
  _DatabaseTargetAdapter() : super('target');

  int _searchCalls = 0;

  @override
  Object? _targetData(String path) {
    if (path == '/api/v2/apps/installed/search') {
      _searchCalls++;
      final apps = <Map<String, Object?>>[
        {
          'id': 9,
          'name': 'mysql',
          'appKey': 'mysql',
          'version': '1.0',
          'status': 'Running',
          'httpPort': 3306,
        },
        if (_searchCalls > 1)
          {
            'id': 2,
            'name': 'wordpress',
            'appKey': 'wordpress',
            'version': '1.0',
            'status': 'Running',
            'appType': 'website',
            'httpPort': 8080,
          },
      ];
      return {'total': apps.length, 'items': apps};
    }
    return switch (path) {
      '/api/v2/databases/search' => {
        'total': 1,
        'items': [
          {
            'id': 3,
            'createdAt': '2026-01-01 00:00:00',
            'name': 'wp',
            'from': 'local',
            'mysqlName': 'mysql',
            'format': 'utf8mb4',
            'collation': 'utf8mb4_general_ci',
            'username': 'wp',
            'password': 'secret',
            'permission': '%',
            'isDelete': false,
            'description': '',
          },
        ],
      },
      '/api/v2/apps/wordpress' => {
        'id': 7,
        'name': 'WordPress',
        'key': 'wordpress',
        'versions': ['1.0'],
        'type': 'website',
        'resource': '',
      },
      '/api/v2/apps/detail/7/1.0/app' => {
        'id': 7,
        'appId': 7,
        'version': '1.0',
        'dockerCompose': 'services: {}',
        'params': {
          'formFields': [
            {
              'envKey': 'DB_NAME',
              'default': '',
              'required': true,
              'type': 'text',
              'edit': true,
              'labelZh': 'DB',
              'labelEn': 'DB',
            },
          ],
        },
      },
      '/api/v2/apps/installed/info/2' => {
        'id': 2,
        'name': 'wordpress',
        'version': '1.0',
        'status': 'Running',
        'message': '',
        'httpPort': 8080,
        'container': 'wordpress',
        'composePath': '',
        'appKey': 'wordpress',
      },
      '/api/v2/backups/local' => '/tmp/target-backups',
      '/api/v2/backups/backup' => {'id': 99, 'status': 'Success'},
      '/api/v2/logs/tasks/read' => {
        'end': true,
        'path': '',
        'total': 0,
        'taskStatus': 'Success',
        'lines': <String>[],
        'scope': '',
        'totalLines': 0,
      },
      _ => <String, Object?>{},
    };
  }
}

class _DatabaseInstallTargetAdapter extends _MigrationAdapter {
  _DatabaseInstallTargetAdapter() : super('target');

  final Set<String> _installed = <String>{};

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v2/apps/install') {
      final data = options.data;
      if (data is Map && data['name'] is String) {
        _installed.add(data['name'] as String);
      }
    }
    return super.fetch(options, requestStream, cancelFuture);
  }

  @override
  Object? _targetData(String path) {
    if (path == '/api/v2/apps/installed/search') {
      final items = <Map<String, Object?>>[
        if (_installed.contains('mysql'))
          {
            'id': 10,
            'name': 'mysql',
            'appKey': 'mysql',
            'version': '8.0',
            'status': 'Running',
            'httpPort': 3306,
            'appType': 'database',
            'linkDB': false,
          },
        if (_installed.contains('wordpress'))
          {
            'id': 2,
            'name': 'wordpress',
            'appKey': 'wordpress',
            'version': '1.0',
            'status': 'Running',
            'httpPort': 8080,
            'appType': 'website',
          },
      ];
      return {'total': items.length, 'items': items};
    }
    return switch (path) {
      '/api/v2/apps/mysql' => {
        'id': 20,
        'name': 'MySQL',
        'key': 'mysql',
        'versions': ['8.0'],
        'type': 'database',
        'resource': '',
      },
      '/api/v2/apps/detail/20/8.0/app' => {
        'id': 20,
        'appId': 20,
        'version': '8.0',
        'dockerCompose': 'services: {}',
        'params': {
          'formFields': [
            {
              'envKey': 'PANEL_DB_ROOT_PASSWORD',
              'default': 'rootpass',
              'required': true,
              'type': 'text',
              'edit': true,
              'labelZh': '密码',
              'labelEn': 'Password',
            },
          ],
        },
      },
      _ => super._targetData(path),
    };
  }
}

class _NameConflictTargetAdapter extends _MigrationAdapter {
  _NameConflictTargetAdapter() : super('target');

  bool _removed = false;
  bool _installed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/v2/apps/installed/op') {
      _removed = true;
    }
    if (options.path == '/api/v2/apps/install') {
      _installed = true;
    }
    return super.fetch(options, requestStream, cancelFuture);
  }

  @override
  Object? _targetData(String path) {
    if (path == '/api/v2/apps/installed/search') {
      final present = !_removed || _installed;
      return {
        'total': present ? 1 : 0,
        'items': present
            ? [
                {
                  'id': 2,
                  'name': 'wordpress',
                  'appKey': 'wordpress',
                  'version': '1.0',
                  'status': 'Running',
                  'appType': 'website',
                  'httpPort': 8080,
                },
              ]
            : const [],
      };
    }
    return super._targetData(path);
  }
}

class _PortConflictTargetAdapter extends _MigrationAdapter {
  _PortConflictTargetAdapter()
    : super(
        'target',
        targetFormFields: [
          {
            'envKey': 'PANEL_APP_PORT_HTTP',
            'default': '8080',
            'required': true,
            'type': 'text',
            'edit': true,
            'labelZh': '端口',
            'labelEn': 'Port',
          },
        ],
      );

  int _searchCalls = 0;

  @override
  Object? _targetData(String path) {
    if (path == '/api/v2/apps/installed/search') {
      _searchCalls++;
      final apps = <Map<String, Object?>>[
        {
          'id': 9,
          'name': 'other',
          'appKey': 'other',
          'version': '1.0',
          'status': 'Running',
          'httpPort': 8080,
        },
        if (_searchCalls > 1)
          {
            'id': 2,
            'name': 'wordpress',
            'appKey': 'wordpress',
            'version': '1.0',
            'status': 'Running',
            'appType': 'website',
            'httpPort': 8081,
          },
      ];
      return {'total': apps.length, 'items': apps};
    }
    if (path == '/api/v2/apps/installed/info/2') {
      return {
        'id': 2,
        'name': 'wordpress',
        'version': '1.0',
        'status': 'Running',
        'message': '',
        'httpPort': 8081,
        'container': 'wordpress',
        'composePath': '',
        'appKey': 'wordpress',
      };
    }
    return super._targetData(path);
  }
}

Map<String, Object?> _sourceResponses() => {
  '/api/v2/apps/installed/search': {
    'total': 1,
    'items': [
      {
        'id': 1,
        'name': 'wordpress',
        'appKey': 'wordpress',
        'version': '1.0',
        'status': 'Running',
        'appType': 'website',
        'httpPort': 8080,
        'linkDB': true,
      },
    ],
  },
  '/api/v2/apps/installed/info/1': {
    'id': 1,
    'name': 'wordpress',
    'version': '1.0',
    'status': 'Running',
    'message': '',
    'httpPort': 8080,
    'container': 'wordpress',
    'composePath': '',
    'appKey': 'wordpress',
    'env': {'DB_NAME': 'wp'},
  },
  '/api/v2/apps/installed/params/1': {
    'params': [
      {'key': 'DB_NAME', 'value': 'wp'},
    ],
    'dockerCompose': '',
    'containerName': 'wordpress',
    'allowPort': true,
    'restartPolicy': 'always',
    'cpuQuota': 0,
    'memoryLimit': 0,
    'memoryUnit': 'MB',
    'editCompose': false,
  },
};

Map<String, Object?> _targetResponses({
  List<Map<String, Object?>>? installed,
}) => {
  '/api/v2/apps/installed/search': {
    'total': installed?.length ?? 0,
    'items': installed ?? const [],
  },
  '/api/v2/apps/wordpress': {
    'id': 7,
    'name': 'WordPress',
    'key': 'wordpress',
    'versions': ['1.0'],
    'type': 'website',
    'resource': '',
  },
  '/api/v2/apps/detail/7/1.0/app': {
    'id': 7,
    'appId': 7,
    'version': '1.0',
    'dockerCompose': 'services: {}',
    'params': {
      'formFields': [
        {
          'envKey': 'DB_NAME',
          'default': '',
          'required': true,
          'type': 'text',
          'edit': true,
          'labelZh': 'DB',
          'labelEn': 'DB',
        },
      ],
    },
  },
};

DioClient _client(Map<String, Object?> responses) {
  final client = DioClient(
    baseUrl: 'http://127.0.0.1:1',
    apiKey: 'test',
    userAgent: 'test',
  );
  client.raw.httpClientAdapter = _MapAdapter(responses);
  return client;
}

DioClient _clientWithAdapter(HttpClientAdapter adapter) {
  final client = DioClient(
    baseUrl: 'http://127.0.0.1:1',
    apiKey: 'test',
    userAgent: 'test',
  );
  client.raw.httpClientAdapter = adapter;
  return client;
}

void main() {
  test('scan marks a matching app as runnable', () async {
    final source = _client(_sourceResponses());
    final target = _client(_targetResponses());
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: Directory.systemTemp,
    );

    final plan = await service.scan();

    expect(plan.apps, hasLength(1));
    expect(plan.apps.single.canRun, isTrue);
    expect(plan.apps.single.targetDetail?.key, 'wordpress');
  });

  test('scan blocks database config that is not linked', () async {
    final temp = Directory.systemTemp.createTempSync('onedash-migration');
    addTearDown(() => temp.delete(recursive: true));
    final sourceAdapter = _MigrationAdapter(
      'source',
      sourceApps: [
        {
          'id': 1,
          'name': 'wordpress',
          'appKey': 'wordpress',
          'version': '1.0',
          'status': 'Running',
          'appType': 'website',
          'httpPort': 8080,
          'linkDB': false,
        },
      ],
    );
    final targetAdapter = _MigrationAdapter('target');
    final source = _clientWithAdapter(sourceAdapter);
    final target = _clientWithAdapter(targetAdapter);
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: temp,
    );

    final plan = await service.scan();

    expect(
      plan.apps.single.issues.map((issue) => issue.code),
      contains('external_database_unsupported'),
    );
    expect(plan.apps.single.canRun, isFalse);
  });

  test('scan blocks a target name conflict', () async {
    final source = _client(_sourceResponses());
    final target = _client(
      _targetResponses(
        installed: [
          {
            'id': 2,
            'name': 'wordpress',
            'appKey': 'wordpress',
            'version': '1.0',
            'status': 'Running',
            'httpPort': 8080,
          },
        ],
      ),
    );
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: Directory.systemTemp,
    );

    final plan = await service.scan();

    expect(plan.apps.single.canRun, isFalse);
    expect(
      plan.apps.single.issues.map((issue) => issue.code),
      contains('target_name_conflict'),
    );
  });

  test('advanced mode replaces a conflicting target app', () async {
    final temp = Directory.systemTemp.createTempSync('onedash-migration');
    addTearDown(() => temp.delete(recursive: true));
    final sourceAdapter = _MigrationAdapter('source');
    final targetAdapter = _NameConflictTargetAdapter();
    final source = _clientWithAdapter(sourceAdapter);
    final target = _clientWithAdapter(targetAdapter);
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: temp,
    );

    final plan = await service.scan();
    final app = plan.apps.single;
    expect(app.canRun, isFalse);
    expect(
      app.canRunWith(
        const MigrationOptions(
          allowNameConflict: true,
          allowPortConflict: true,
        ),
      ),
      isTrue,
    );

    final result = await service.migrate(
      app,
      options: const MigrationOptions(
        allowNameConflict: true,
        allowPortConflict: true,
      ),
    );

    expect(result.targetInstallId, 2);
    final uninstall = targetAdapter.requests
        .where((request) => request.path == '/api/v2/apps/installed/op')
        .toList();
    expect(uninstall, hasLength(1));
    final body = uninstall.single.data as Map<String, dynamic>;
    expect(body['operate'], 'delete');
    expect(body['deleteDB'], isFalse);
    expect(targetAdapter.paths, contains('/api/v2/apps/install'));
  });

  test('scan reports a missing required install parameter', () async {
    final sourceResponses = _sourceResponses();
    sourceResponses['/api/v2/apps/installed/info/1'] = {
      'id': 1,
      'name': 'wordpress',
      'version': '1.0',
      'status': 'Running',
      'message': '',
      'httpPort': 8080,
      'container': 'wordpress',
      'composePath': '',
      'appKey': 'wordpress',
      'env': <String, String>{},
    };
    sourceResponses['/api/v2/apps/installed/params/1'] = {
      'params': <Map<String, Object?>>[],
      'dockerCompose': '',
      'containerName': 'wordpress',
      'allowPort': true,
      'restartPolicy': 'always',
      'cpuQuota': 0,
      'memoryLimit': 0,
      'memoryUnit': 'MB',
      'editCompose': false,
    };
    final source = _client(sourceResponses);
    final target = _client(_targetResponses());
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: Directory.systemTemp,
    );

    final plan = await service.scan();

    expect(
      plan.apps.single.issues.map((issue) => issue.code),
      contains('missing_required_param'),
    );
  });

  test('scan blocks an existing target database', () async {
    final sourceResponses = _sourceResponses();
    sourceResponses['/api/v2/apps/installed/info/1'] = {
      'id': 1,
      'name': 'wordpress',
      'version': '1.0',
      'status': 'Running',
      'message': '',
      'httpPort': 8080,
      'container': 'wordpress',
      'composePath': '',
      'appKey': 'wordpress',
      'env': {'DB_NAME': 'wp', 'PANEL_DB_HOST_NAME': 'mysql'},
    };
    final targetResponses = _targetResponses(
      installed: [
        {
          'id': 9,
          'name': 'mysql',
          'appKey': 'mysql',
          'version': '1.0',
          'status': 'Running',
          'httpPort': 3306,
        },
      ],
    );
    targetResponses['/api/v2/databases/search'] = {
      'total': 1,
      'items': [
        {
          'id': 3,
          'createdAt': '2026-01-01 00:00:00',
          'name': 'wp',
          'from': 'local',
          'mysqlName': 'mysql',
          'format': 'utf8mb4',
          'collation': 'utf8mb4_general_ci',
          'username': 'wp',
          'password': 'secret',
          'permission': '%',
          'isDelete': false,
          'description': '',
        },
      ],
    };
    final source = _client(sourceResponses);
    final target = _client(targetResponses);
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: Directory.systemTemp,
    );

    final plan = await service.scan();

    expect(
      plan.apps.single.issues.map((issue) => issue.code),
      contains('target_database_conflict'),
    );
    expect(plan.apps.single.canRun, isFalse);
    expect(
      plan.apps.single.canRunWith(
        const MigrationOptions(allowDatabaseOverwrite: true),
      ),
      isTrue,
    );
  });

  test('scan allows a version mismatch only in advanced mode', () async {
    final targetResponses = _targetResponses();
    targetResponses['/api/v2/apps/wordpress'] = {
      'id': 7,
      'name': 'WordPress',
      'key': 'wordpress',
      'versions': ['2.0'],
      'type': 'website',
      'resource': '',
    };
    targetResponses['/api/v2/apps/detail/7/2.0/app'] = {
      'id': 7,
      'appId': 7,
      'version': '2.0',
      'dockerCompose': 'services: {}',
      'params': {
        'formFields': [
          {
            'envKey': 'DB_NAME',
            'default': '',
            'required': true,
            'type': 'text',
            'edit': true,
            'labelZh': 'DB',
            'labelEn': 'DB',
          },
        ],
      },
    };
    final source = _client(_sourceResponses());
    final target = _client(targetResponses);
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: Directory.systemTemp,
    );

    final plan = await service.scan();

    expect(plan.apps.single.targetVersion, '2.0');
    expect(plan.apps.single.canRun, isFalse);
    expect(
      plan.apps.single.issues.map((issue) => issue.code),
      contains('version_mismatch'),
    );
    expect(
      plan.apps.single.canRunWith(
        const MigrationOptions(allowVersionMismatch: true),
      ),
      isTrue,
    );
  });

  test(
    'migrate backs up a conflicting target database in advanced mode',
    () async {
      final temp = Directory.systemTemp.createTempSync('onedash-migration');
      addTearDown(() => temp.delete(recursive: true));
      final sourceAdapter = _MigrationAdapter(
        'source',
        sourceEnv: {'DB_NAME': 'wp', 'PANEL_DB_HOST_NAME': 'mysql'},
      );
      final targetAdapter = _DatabaseTargetAdapter();
      final source = _clientWithAdapter(sourceAdapter);
      final target = _clientWithAdapter(targetAdapter);
      addTearDown(source.dispose);
      addTearDown(target.dispose);
      final service = AppMigrationService(
        sourceClient: source,
        targetClient: target,
        tempDir: temp,
      );

      final plan = await service.scan();
      final result = await service.migrate(
        plan.apps.single,
        options: const MigrationOptions(allowDatabaseOverwrite: true),
      );

      expect(result.targetInstallId, 2);
      final backupRequests = targetAdapter.requests.where(
        (request) => request.path == '/api/v2/backups/backup',
      );
      expect(backupRequests, hasLength(1));
      final body = backupRequests.single.data as Map<String, dynamic>;
      expect(body['type'], 'mysql');
      expect(body['name'], 'mysql');
      expect(body['detailName'], 'wp');
    },
  );

  test(
    'migrate installs a missing target database service in advanced mode',
    () async {
      final temp = Directory.systemTemp.createTempSync('onedash-migration');
      addTearDown(() => temp.delete(recursive: true));
      final sourceAdapter = _MigrationAdapter(
        'source',
        sourceApps: [
          {
            'id': 10,
            'name': 'mysql',
            'appKey': 'mysql',
            'version': '8.0',
            'status': 'Running',
            'httpPort': 3306,
            'appType': 'database',
          },
          {
            'id': 1,
            'name': 'wordpress',
            'appKey': 'wordpress',
            'version': '1.0',
            'status': 'Running',
            'appType': 'website',
            'httpPort': 8080,
            'linkDB': true,
          },
        ],
        sourceEnv: {'DB_NAME': 'wp', 'PANEL_DB_HOST_NAME': 'mysql'},
        sourceParams: [
          {'key': 'DB_NAME', 'value': 'wp'},
        ],
      );
      final targetAdapter = _DatabaseInstallTargetAdapter();
      final source = _clientWithAdapter(sourceAdapter);
      final target = _clientWithAdapter(targetAdapter);
      addTearDown(source.dispose);
      addTearDown(target.dispose);
      final service = AppMigrationService(
        sourceClient: source,
        targetClient: target,
        tempDir: temp,
      );

      final plan = await service.scan();
      final wordpress = plan.apps.firstWhere(
        (item) => item.source.name == 'wordpress',
      );
      expect(
        wordpress.issues.map((issue) => issue.code),
        contains('target_database_missing'),
      );
      expect(wordpress.canRun, isFalse);
      expect(
        wordpress.canRunWith(
          const MigrationOptions(allowDatabaseInstall: true),
        ),
        isTrue,
      );

      final result = await service.migrate(
        wordpress,
        options: const MigrationOptions(allowDatabaseInstall: true),
      );

      expect(result.targetInstallId, 2);
      final installs = targetAdapter.requests
          .where((request) => request.path == '/api/v2/apps/install')
          .toList();
      expect(installs, hasLength(2));
      expect((installs.first.data as Map<String, dynamic>)['name'], 'mysql');
      final appBody = installs.last.data as Map<String, dynamic>;
      expect(appBody['name'], 'wordpress');
      final params = appBody['params'] as Map<String, dynamic>;
      expect(params['PANEL_DB_HOST_NAME'], 'mysql');
      expect(params['DB_NAME'], 'wp');
      expect(targetAdapter.paths, contains('/api/v2/backups/recover/byupload'));
    },
  );

  test('migrate installs, backs up, transfers and recovers', () async {
    final temp = Directory.systemTemp.createTempSync('onedash-migration');
    addTearDown(() => temp.delete(recursive: true));
    final sourceAdapter = _MigrationAdapter('source');
    final targetAdapter = _MigrationAdapter('target');
    final source = _clientWithAdapter(sourceAdapter);
    final target = _clientWithAdapter(targetAdapter);
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: temp,
    );

    final plan = await service.scan();
    final result = await service.migrate(plan.apps.single);

    expect(plan.apps.single.canRun, isTrue);
    expect(result.targetInstallId, 2);
    expect(result.recordFileName, 'wordpress.tar.gz');
    expect(sourceAdapter.paths, contains('/api/v2/backups/backup'));
    expect(sourceAdapter.paths, contains('/api/v2/backups/record/download'));
    expect(targetAdapter.paths, contains('/api/v2/apps/install'));
    expect(targetAdapter.paths, contains('/api/v2/files/upload'));
    expect(targetAdapter.paths, contains('/api/v2/backups/recover/byupload'));
    expect(targetAdapter.paths, contains('/api/v2/logs/tasks/read'));
  });

  test(
    'migrate stops and restarts the source app in consistency mode',
    () async {
      final temp = Directory.systemTemp.createTempSync('onedash-migration');
      addTearDown(() => temp.delete(recursive: true));
      final sourceAdapter = _MigrationAdapter('source');
      final targetAdapter = _MigrationAdapter('target');
      final source = _clientWithAdapter(sourceAdapter);
      final target = _clientWithAdapter(targetAdapter);
      addTearDown(source.dispose);
      addTearDown(target.dispose);
      final service = AppMigrationService(
        sourceClient: source,
        targetClient: target,
        tempDir: temp,
      );

      final plan = await service.scan();
      await service.migrate(
        plan.apps.single,
        options: const MigrationOptions(stopSourceForBackup: true),
      );

      final operations = sourceAdapter.requests
          .where((request) => request.path == '/api/v2/apps/installed/op')
          .toList();
      expect(
        operations
            .map((request) => (request.data as Map<String, dynamic>)['operate'])
            .toList(),
        ['stop', 'start'],
      );
      final stopIndex = sourceAdapter.requests.indexWhere(
        (request) =>
            request.path == '/api/v2/apps/installed/op' &&
            (request.data as Map<String, dynamic>)['operate'] == 'stop',
      );
      final backupIndex = sourceAdapter.requests.indexWhere(
        (request) => request.path == '/api/v2/backups/backup',
      );
      final startIndex = sourceAdapter.requests.indexWhere(
        (request) =>
            request.path == '/api/v2/apps/installed/op' &&
            (request.data as Map<String, dynamic>)['operate'] == 'start',
      );
      expect(stopIndex, lessThan(backupIndex));
      expect(backupIndex, lessThan(startIndex));
    },
  );

  test(
    'consistency mode leaves an already stopped source app stopped',
    () async {
      final temp = Directory.systemTemp.createTempSync('onedash-migration');
      addTearDown(() => temp.delete(recursive: true));
      final sourceAdapter = _MigrationAdapter(
        'source',
        sourceApps: [
          {
            'id': 1,
            'name': 'wordpress',
            'appKey': 'wordpress',
            'version': '1.0',
            'status': 'Stopped',
            'appType': 'website',
            'httpPort': 8080,
            'linkDB': true,
          },
        ],
      );
      final targetAdapter = _MigrationAdapter('target');
      final source = _clientWithAdapter(sourceAdapter);
      final target = _clientWithAdapter(targetAdapter);
      addTearDown(source.dispose);
      addTearDown(target.dispose);
      final service = AppMigrationService(
        sourceClient: source,
        targetClient: target,
        tempDir: temp,
      );

      final plan = await service.scan();
      await service.migrate(
        plan.apps.single,
        options: const MigrationOptions(stopSourceForBackup: true),
      );

      expect(
        sourceAdapter.requests
            .where((request) => request.path == '/api/v2/apps/installed/op')
            .toList(),
        isEmpty,
      );
    },
  );

  test(
    'advanced mode migrates a port conflict on a free target port',
    () async {
      final temp = Directory.systemTemp.createTempSync('onedash-migration');
      addTearDown(() => temp.delete(recursive: true));
      final sourceAdapter = _MigrationAdapter(
        'source',
        sourceParams: [
          {'key': 'DB_NAME', 'value': 'wp'},
          {'key': 'PANEL_APP_PORT_HTTP', 'value': 8080},
        ],
      );
      final targetAdapter = _PortConflictTargetAdapter();
      final source = _clientWithAdapter(sourceAdapter);
      final target = _clientWithAdapter(targetAdapter);
      addTearDown(source.dispose);
      addTearDown(target.dispose);
      final service = AppMigrationService(
        sourceClient: source,
        targetClient: target,
        tempDir: temp,
      );

      final plan = await service.scan();
      expect(
        plan.apps.single.issues.map((issue) => issue.code),
        contains('port_conflict'),
      );
      expect(plan.apps.single.canRun, isFalse);
      expect(
        plan.apps.single.canRunWith(
          const MigrationOptions(allowPortConflict: true),
        ),
        isTrue,
      );

      await service.migrate(
        plan.apps.single,
        options: const MigrationOptions(allowPortConflict: true),
      );

      final install = targetAdapter.requests.firstWhere(
        (request) => request.path == '/api/v2/apps/install',
      );
      final body = install.data as Map<String, dynamic>;
      final params = body['params'] as Map<String, dynamic>;
      expect(params['PANEL_APP_PORT_HTTP'], 8081);
    },
  );

  test('scan orders app dependencies before dependants', () async {
    final temp = Directory.systemTemp.createTempSync('onedash-migration');
    addTearDown(() => temp.delete(recursive: true));
    final source = _clientWithAdapter(
      _MapAdapter({
        '/api/v2/apps/installed/search': {
          'total': 2,
          'items': [
            {
              'id': 1,
              'name': 'zeta',
              'appKey': 'zeta',
              'version': '1.0',
              'status': 'Running',
              'appType': 'website',
              'httpPort': 0,
            },
            {
              'id': 2,
              'name': 'alpha',
              'appKey': 'alpha',
              'version': '1.0',
              'status': 'Running',
              'appType': 'website',
              'httpPort': 0,
              'resourceKeys': ['zeta'],
            },
          ],
        },
        '/api/v2/apps/installed/info/1': _appInfo(1, 'zeta'),
        '/api/v2/apps/installed/info/2': _appInfo(2, 'alpha'),
        '/api/v2/apps/installed/params/1': _appParams('zeta'),
        '/api/v2/apps/installed/params/2': _appParams('alpha'),
      }),
    );
    final target = _clientWithAdapter(
      _MapAdapter({
        '/api/v2/apps/installed/search': {'total': 0, 'items': const []},
        '/api/v2/apps/zeta': _appDetail(11, 'zeta'),
        '/api/v2/apps/alpha': _appDetail(12, 'alpha'),
        '/api/v2/apps/detail/11/1.0/app': _appConfig(11),
        '/api/v2/apps/detail/12/1.0/app': _appConfig(12),
      }),
    );
    addTearDown(source.dispose);
    addTearDown(target.dispose);
    final service = AppMigrationService(
      sourceClient: source,
      targetClient: target,
      tempDir: temp,
    );

    final plan = await service.scan();

    expect(plan.apps.map((app) => app.source.name), ['zeta', 'alpha']);
  });
}

Map<String, Object?> _appInfo(int id, String name) => {
  'id': id,
  'name': name,
  'version': '1.0',
  'status': 'Running',
  'message': '',
  'httpPort': 0,
  'container': name,
  'composePath': '',
  'appKey': name,
  'env': <String, Object?>{},
};

Map<String, Object?> _appParams(String name) => {
  'params': const [],
  'dockerCompose': '',
  'containerName': name,
  'allowPort': true,
  'restartPolicy': 'always',
  'cpuQuota': 0,
  'memoryLimit': 0,
  'memoryUnit': 'MB',
  'editCompose': false,
};

Map<String, Object?> _appDetail(int id, String key) => {
  'id': id,
  'name': key,
  'key': key,
  'versions': ['1.0'],
  'type': 'website',
  'resource': '',
};

Map<String, Object?> _appConfig(int id) => {
  'id': id,
  'appId': id,
  'version': '1.0',
  'dockerCompose': '',
  'params': {'formFields': const []},
};
