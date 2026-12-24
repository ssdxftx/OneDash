import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/dio_client.dart';
import 'package:onedash/data/services/database_migration_service.dart';
import 'package:onedash/domain/entities/data_migration_plan.dart';

class _DatabaseAdapter implements HttpClientAdapter {
  _DatabaseAdapter({required this.instances, this.databases = const {}});

  final List<Map<String, Object?>> instances;
  final Map<String, List<Map<String, Object?>>> databases;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final Object? data;
    if (path.startsWith('/api/v2/databases/db/list/')) {
      data = instances;
    } else if (path == '/api/v2/databases/search' ||
        path == '/api/v2/databases/pg/search' ||
        path == '/api/v2/databases/mongodb/search') {
      final body = options.data is Map
          ? Map<String, Object?>.from(options.data as Map)
          : const <String, Object?>{};
      final instance = body['database']?.toString() ?? '';
      final records = databases[instance] ?? const [];
      data = {'total': records.length, 'items': records};
    } else {
      data = const <String, Object?>{};
    }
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

Map<String, Object?> _instance({
  required String type,
  String database = 'mysql',
  String from = 'local',
}) {
  return {
    'id': 1,
    'type': type,
    'from': from,
    'database': database,
    'version': '8.0',
    'address': '127.0.0.1',
  };
}

Map<String, Object?> _database({
  required String name,
  String instance = 'mysql',
  String? postgresqlName,
}) {
  return {
    'id': 1,
    'createdAt': '',
    'name': name,
    'from': 'local',
    'mysqlName': instance,
    if (postgresqlName != null) 'postgresqlName': postgresqlName,
    'format': 'utf8mb4',
    'collation': '',
    'username': '',
    'password': '',
    'permission': '',
    'isDelete': false,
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

Future<List<DatabaseMigrationPlan>> _scan({
  required List<Map<String, Object?>> sourceInstances,
  required List<Map<String, Object?>> targetInstances,
  Map<String, List<Map<String, Object?>>> sourceDatabases = const {},
  Map<String, List<Map<String, Object?>>> targetDatabases = const {},
}) async {
  final service = DatabaseMigrationService(
    sourceClient: _client(
      _DatabaseAdapter(instances: sourceInstances, databases: sourceDatabases),
    ),
    targetClient: _client(
      _DatabaseAdapter(instances: targetInstances, databases: targetDatabases),
    ),
    tempDir: Directory.systemTemp,
  );
  return service.scan();
}

void main() {
  test(
    'MySQL database with missing target is blocked unless creation is allowed',
    () async {
      final plans = await _scan(
        sourceInstances: [_instance(type: 'mysql')],
        targetInstances: [_instance(type: 'mysql')],
        sourceDatabases: {
          'mysql': [_database(name: 'wp'), _database(name: 'mysql')],
        },
      );
      expect(plans, hasLength(1));
      final plan = plans.single;
      expect(plan.sourceName, 'wp');
      expect(plan.canRun, isFalse);
      expect(
        plan.issues.any((issue) => issue.code == 'target_database_missing'),
        isTrue,
      );
      expect(
        plan.issues.any(
          (issue) => issue.code == 'target_database_credentials_generated',
        ),
        isTrue,
      );
      expect(
        plan.canRunWith(
          const DatabaseMigrationOptions(allowCreateTargetDatabase: true),
        ),
        isTrue,
      );
    },
  );

  test('existing target database requires overwrite permission', () async {
    final plans = await _scan(
      sourceInstances: [_instance(type: 'mysql')],
      targetInstances: [_instance(type: 'mysql')],
      sourceDatabases: {
        'mysql': [_database(name: 'wp')],
      },
      targetDatabases: {
        'mysql': [_database(name: 'wp')],
      },
    );
    final plan = plans.single;
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_database_conflict'),
      isTrue,
    );
    expect(
      plan.canRunWith(
        const DatabaseMigrationOptions(allowDatabaseOverwrite: true),
      ),
      isTrue,
    );
  });

  test(
    'Redis is blocked because recover-by-upload has no Redis branch',
    () async {
      final plans = await _scan(
        sourceInstances: [_instance(type: 'redis', database: 'redis')],
        targetInstances: [_instance(type: 'redis', database: 'redis')],
      );
      final plan = plans.single;
      expect(plan.canRun, isFalse);
      expect(
        plan.issues.any((issue) => issue.code == 'redis_upload_unsupported'),
        isTrue,
      );
    },
  );

  test('missing target instance blocks migration', () async {
    final plans = await _scan(
      sourceInstances: [_instance(type: 'mysql')],
      targetInstances: const [],
      sourceDatabases: {
        'mysql': [_database(name: 'wp')],
      },
    );
    final plan = plans.single;
    expect(
      plan.issues.any(
        (issue) => issue.code == 'target_database_instance_missing',
      ),
      isTrue,
    );
    expect(plan.canRun, isFalse);
  });

  test(
    'missing target instance can be auto-installed in advanced mode',
    () async {
      final plans = await _scan(
        sourceInstances: [_instance(type: 'mysql')],
        targetInstances: const [],
        sourceDatabases: {
          'mysql': [_database(name: 'wp')],
        },
      );
      final plan = plans.single;
      expect(
        plan.issues.any(
          (issue) => issue.code == 'target_database_instance_missing',
        ),
        isTrue,
      );
      expect(
        plan.canRunWith(
          const DatabaseMigrationOptions(
            allowCreateTargetInstance: true,
            allowCreateTargetDatabase: true,
          ),
        ),
        isTrue,
      );
    },
  );

  test('MySQL cluster database supports target database creation', () async {
    final plans = await _scan(
      sourceInstances: [_instance(type: 'mysql-cluster')],
      targetInstances: [_instance(type: 'mysql-cluster')],
      sourceDatabases: {
        'mysql': [_database(name: 'wp')],
      },
    );
    final plan = plans.single;
    expect(
      plan.issues.any((issue) => issue.code == 'redis_upload_unsupported'),
      isFalse,
    );
    expect(
      plan.canRunWith(
        const DatabaseMigrationOptions(allowCreateTargetDatabase: true),
      ),
      isTrue,
    );
  });
}
