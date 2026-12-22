import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/dio_client.dart';
import 'package:onedash/data/services/website_migration_service.dart';
import 'package:onedash/domain/entities/data_migration_plan.dart';

class _WebsiteAdapter implements HttpClientAdapter {
  _WebsiteAdapter({
    required this.kind,
    this.sourceWebsite,
    this.targetWebsites = const [],
    this.targetApps = const [],
    this.targetRuntimes = const [],
    this.sourceDatabases = const [],
    this.targetDatabases = const [],
  });

  final String kind;
  final Map<String, Object?>? sourceWebsite;
  final List<Map<String, Object?>> targetWebsites;
  final List<Map<String, Object?>> targetApps;
  final List<Map<String, Object?>> targetRuntimes;
  final List<Map<String, Object?>> sourceDatabases;
  final List<Map<String, Object?>> targetDatabases;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final Object? data;
    if (path == '/api/v2/websites/search') {
      data = {
        'total': kind == 'source'
            ? (sourceWebsite == null ? 0 : 1)
            : targetWebsites.length,
        'items': kind == 'source'
            ? [if (sourceWebsite != null) sourceWebsite!]
            : targetWebsites,
      };
    } else if (path == '/api/v2/websites/1') {
      data = sourceWebsite ?? const <String, Object?>{};
    } else if (path == '/api/v2/groups/search') {
      data = [
        {'id': 1, 'name': 'Default', 'isDefault': true},
      ];
    } else if (path == '/api/v2/apps/installed/search') {
      data = {'total': targetApps.length, 'items': targetApps};
    } else if (path == '/api/v2/runtimes/search') {
      data = {'total': targetRuntimes.length, 'items': targetRuntimes};
    } else if (path.startsWith('/api/v2/databases/db/list/')) {
      data = [
        {
          'id': 1,
          'type': 'mysql',
          'from': 'local',
          'database': 'mysql',
          'version': '8.0',
          'address': '127.0.0.1',
        },
      ];
    } else if (path == '/api/v2/databases/search' ||
        path == '/api/v2/databases/pg/search') {
      final records = kind == 'source' ? sourceDatabases : targetDatabases;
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

Map<String, Object?> _website({
  String type = 'static',
  String alias = 'example.com',
  String appName = '',
  String runtimeName = '',
  int dbID = 0,
  String dbType = '',
  int websiteSSLID = 0,
  bool ssl = false,
  String protocol = 'http',
}) {
  return {
    'id': 1,
    'alias': alias,
    'primaryDomain': alias,
    'status': 'Running',
    'type': type,
    'protocol': protocol,
    'expireDate': '',
    'sslExpireDate': '',
    'remark': '',
    'createdAt': '',
    'updatedAt': '',
    'siteDir': '/www/$alias',
    'sitePath': '/www/$alias',
    'runtimeName': runtimeName,
    'runtimeType': 'php',
    'dbID': dbID,
    'dbType': dbType,
    'appName': appName,
    'webSiteGroupId': 1,
    'webSiteSSLId': websiteSSLID,
    'domains': [
      {'id': 1, 'domain': alias, 'port': 80, 'ssl': ssl},
    ],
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

Future<WebsiteMigrationPlan> _scan({
  required Map<String, Object?> source,
  List<Map<String, Object?>> targetWebsites = const [],
  List<Map<String, Object?>> targetApps = const [],
  List<Map<String, Object?>> targetRuntimes = const [],
  List<Map<String, Object?>> sourceDatabases = const [],
  List<Map<String, Object?>> targetDatabases = const [],
}) async {
  final service = WebsiteMigrationService(
    sourceClient: _client(
      _WebsiteAdapter(
        kind: 'source',
        sourceWebsite: source,
        sourceDatabases: sourceDatabases,
      ),
    ),
    targetClient: _client(
      _WebsiteAdapter(
        kind: 'target',
        targetWebsites: targetWebsites,
        targetApps: targetApps,
        targetRuntimes: targetRuntimes,
        targetDatabases: targetDatabases,
      ),
    ),
    tempDir: Directory.systemTemp,
  );
  final plans = await service.scan();
  return plans.single;
}

void main() {
  test('static website scans as runnable when target is empty', () async {
    final plan = await _scan(source: _website());
    expect(plan.canRun, isTrue);
    expect(plan.issues, isEmpty);
    expect(plan.targetGroupId, 1);
    expect(plan.domains, hasLength(1));
  });

  test('target website name conflict is blocking unless advanced', () async {
    final plan = await _scan(source: _website(), targetWebsites: [_website()]);
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_name_conflict'),
      isTrue,
    );
    expect(
      plan.canRunWith(const WebsiteMigrationOptions(allowNameConflict: true)),
      isTrue,
    );
  });

  test('deployment website requires the target app', () async {
    final plan = await _scan(
      source: _website(type: 'deployment', appName: 'wordpress'),
    );
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_app_missing'),
      isTrue,
    );
  });

  test('deployment website runs when the target app exists', () async {
    final plan = await _scan(
      source: _website(type: 'deployment', appName: 'wordpress'),
      targetApps: [
        {
          'id': 10,
          'name': 'wordpress',
          'appKey': 'wordpress',
          'appName': 'WordPress',
          'status': 'Running',
        },
      ],
    );
    expect(plan.canRun, isTrue);
  });

  test('runtime website requires the target runtime', () async {
    final plan = await _scan(
      source: _website(type: 'runtime', runtimeName: 'node'),
    );
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_runtime_missing'),
      isTrue,
    );
  });

  test('runtime website runs when the target runtime exists', () async {
    final plan = await _scan(
      source: _website(type: 'runtime', runtimeName: 'node'),
      targetRuntimes: [
        {'id': 11, 'name': 'node', 'type': 'node', 'status': 'Running'},
      ],
    );
    expect(plan.canRun, isTrue);
  });

  test(
    'website with a linked database maps an existing target database',
    () async {
      final plan = await _scan(
        source: _website(dbID: 1, dbType: 'mysql'),
        sourceDatabases: [
          {'id': 1, 'name': 'wp', 'mysqlName': 'mysql'},
        ],
        targetDatabases: [
          {'id': 2, 'name': 'wp', 'mysqlName': 'mysql'},
        ],
      );
      expect(plan.canRun, isTrue);
      expect(plan.targetDatabaseId, 2);
      expect(
        plan.issues.any(
          (issue) => issue.code == 'website_database_unsupported',
        ),
        isFalse,
      );
    },
  );

  test(
    'website with a linked database blocks when target record is missing',
    () async {
      final plan = await _scan(
        source: _website(dbID: 1, dbType: 'mysql'),
        sourceDatabases: [
          {'id': 1, 'name': 'wp', 'mysqlName': 'mysql'},
        ],
      );
      expect(plan.canRun, isFalse);
      expect(
        plan.issues.any(
          (issue) => issue.code == 'target_database_record_missing',
        ),
        isTrue,
      );
    },
  );

  test(
    'HTTPS website is blocking because certificates are not transferred',
    () async {
      final plan = await _scan(source: _website(websiteSSLID: 3, ssl: true));
      expect(plan.canRun, isFalse);
      expect(
        plan.issues.any((issue) => issue.code == 'website_ssl_unsupported'),
        isTrue,
      );
      expect(
        plan.canRunWith(const WebsiteMigrationOptions(allowSslDowngrade: true)),
        isTrue,
      );
    },
  );

  test('HTTPS protocol is blocking even without an SSL domain flag', () async {
    final plan = await _scan(source: _website(protocol: 'https'));
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'website_ssl_unsupported'),
      isTrue,
    );
    expect(
      plan.canRunWith(const WebsiteMigrationOptions(allowSslDowngrade: true)),
      isTrue,
    );
  });
}
