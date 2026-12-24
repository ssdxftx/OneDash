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
    this.sourceWebsites = const [],
    this.sourceSsl,
    this.targetSsls = const [],
  });

  final String kind;
  final Map<String, Object?>? sourceWebsite;
  final List<Map<String, Object?>> targetWebsites;
  final List<Map<String, Object?>> targetApps;
  final List<Map<String, Object?>> targetRuntimes;
  final List<Map<String, Object?>> sourceDatabases;
  final List<Map<String, Object?>> targetDatabases;
  final List<Map<String, Object?>> sourceWebsites;
  final Map<String, Object?>? sourceSsl;
  final List<Map<String, Object?>> targetSsls;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final Object? data;
    if (path == '/api/v2/websites/search') {
      final sourceItems = sourceWebsites.isNotEmpty
          ? sourceWebsites
          : [if (sourceWebsite != null) sourceWebsite!];
      data = {
        'total': kind == 'source' ? sourceItems.length : targetWebsites.length,
        'items': kind == 'source' ? sourceItems : targetWebsites,
      };
    } else if (path == '/api/v2/websites/ssl/search') {
      data = {'total': targetSsls.length, 'items': targetSsls};
    } else if (path.startsWith('/api/v2/websites/ssl/')) {
      data = sourceSsl ?? const <String, Object?>{};
    } else if (path.startsWith('/api/v2/websites/')) {
      final id = int.tryParse(path.split('/').last);
      final websites = sourceWebsites.isNotEmpty
          ? sourceWebsites
          : [if (sourceWebsite != null) sourceWebsite!];
      data =
          websites.where((website) => website['id'] == id).firstOrNull ??
          sourceWebsite ??
          const <String, Object?>{};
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
  int id = 1,
  String type = 'static',
  String alias = 'example.com',
  String? primaryDomain,
  String appName = '',
  String runtimeName = '',
  int dbID = 0,
  String dbType = '',
  int websiteSSLID = 0,
  bool ssl = false,
  String protocol = 'http',
  String proxy = '',
  String proxyType = 'tcp',
  int parentWebsiteID = 0,
  String streamPorts = '',
  String algorithm = '',
  bool udp = false,
  List<Map<String, Object?>> servers = const [],
}) {
  return {
    'id': id,
    'alias': alias,
    'primaryDomain': primaryDomain ?? alias,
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
    'proxy': proxy,
    'proxyType': proxyType,
    'parentWebsiteID': parentWebsiteID,
    'streamPorts': streamPorts,
    'algorithm': algorithm,
    'udp': udp,
    'servers': servers,
    'domains': [
      {'id': 1, 'domain': alias, 'port': 80, 'ssl': ssl},
    ],
  };
}

Map<String, Object?> _ssl({
  int id = 3,
  String primaryDomain = 'example.com',
  String pem = '-----BEGIN CERTIFICATE-----',
  String privateKey = '-----BEGIN PRIVATE KEY-----',
  String description = 'test',
}) {
  return {
    'id': id,
    'primaryDomain': primaryDomain,
    'pem': pem,
    'privateKey': privateKey,
    'description': description,
    'type': 'upload',
    'status': 'ready',
    'provider': 'manual',
    'expireDate': '',
    'acmeAccountId': 0,
    'domains': primaryDomain,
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
  List<Map<String, Object?>> sourceWebsites = const [],
  Map<String, Object?>? sourceSsl,
  List<Map<String, Object?>> targetSsls = const [],
  String? selectAlias,
}) async {
  final service = WebsiteMigrationService(
    sourceClient: _client(
      _WebsiteAdapter(
        kind: 'source',
        sourceWebsite: source,
        sourceDatabases: sourceDatabases,
        sourceWebsites: sourceWebsites,
        sourceSsl: sourceSsl,
      ),
    ),
    targetClient: _client(
      _WebsiteAdapter(
        kind: 'target',
        targetWebsites: targetWebsites,
        targetApps: targetApps,
        targetRuntimes: targetRuntimes,
        targetDatabases: targetDatabases,
        targetSsls: targetSsls,
      ),
    ),
    tempDir: Directory.systemTemp,
  );
  final plans = await service.scan();
  return selectAlias == null
      ? plans.single
      : plans.firstWhere((plan) => plan.source.alias == selectAlias);
}

void main() {
  test('static website scans as runnable when target is empty', () async {
    final plan = await _scan(source: _website());
    expect(plan.canRun, isTrue);
    expect(plan.issues, isEmpty);
    expect(plan.targetGroupId, 1);
    expect(plan.domains, hasLength(1));
  });

  test('proxy website scans as runnable', () async {
    final plan = await _scan(
      source: _website(
        type: 'proxy',
        proxy: 'http://127.0.0.1:8080',
        proxyType: 'tcp',
      ),
    );
    expect(plan.canRun, isTrue);
    expect(
      plan.issues.any((issue) => issue.code == 'website_type_unsupported'),
      isFalse,
    );
  });

  test('proxy website without upstream is blocking', () async {
    final plan = await _scan(source: _website(type: 'proxy'));
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'source_proxy_missing'),
      isTrue,
    );
  });

  test('stream website scans as runnable without domains', () async {
    final plan = await _scan(
      source: _website(
        type: 'stream',
        primaryDomain: 'stream.example.com',
        streamPorts: '3306',
        algorithm: 'roundrobin',
        udp: true,
        servers: [
          {'server': '127.0.0.1:3306'},
        ],
      ),
    );
    expect(plan.canRun, isTrue);
    expect(plan.domains, isEmpty);
    expect(
      plan.issues.any((issue) => issue.code == 'website_type_unsupported'),
      isFalse,
    );
  });

  test('subsite maps the target parent website', () async {
    final parent = _website(id: 1, alias: 'example.com');
    final child = _website(
      id: 2,
      type: 'subsite',
      alias: 'sub.example.com',
      parentWebsiteID: 1,
    );
    final plan = await _scan(
      source: child,
      sourceWebsites: [parent, child],
      selectAlias: 'sub.example.com',
      targetWebsites: [parent],
    );
    expect(plan.canRun, isTrue);
    expect(plan.targetParentWebsiteId, 1);
  });

  test('subsite blocks when the target parent website is missing', () async {
    final parent = _website(id: 1, alias: 'example.com');
    final child = _website(
      id: 2,
      type: 'subsite',
      alias: 'sub.example.com',
      parentWebsiteID: 1,
    );
    final plan = await _scan(
      source: child,
      sourceWebsites: [parent, child],
      selectAlias: 'sub.example.com',
    );
    expect(plan.canRun, isFalse);
    expect(
      plan.issues.any((issue) => issue.code == 'target_parent_website_missing'),
      isTrue,
    );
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
    expect(
      plan.canRunWith(
        const WebsiteMigrationOptions(allowCreateTargetDependencies: true),
      ),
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
    expect(
      plan.canRunWith(
        const WebsiteMigrationOptions(allowCreateTargetDependencies: true),
      ),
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
      expect(plan.canRun, isFalse);
      expect(plan.targetDatabaseId, 2);
      expect(
        plan.issues.map((issue) => issue.code),
        contains('target_database_conflict'),
      );
      expect(
        plan.canRunWith(
          const WebsiteMigrationOptions(allowDatabaseOverwrite: true),
        ),
        isTrue,
      );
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
      expect(
        plan.canRunWith(
          const WebsiteMigrationOptions(allowCreateTargetDatabase: true),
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

  test('HTTPS website with certificate material scans as runnable', () async {
    final plan = await _scan(
      source: _website(websiteSSLID: 3, ssl: true, protocol: 'https'),
      sourceSsl: _ssl(id: 3),
    );
    expect(plan.canRun, isTrue);
    expect(plan.targetSslId, isNull);
    expect(
      plan.issues.any((issue) => issue.code == 'website_ssl_unsupported'),
      isFalse,
    );
  });

  test('target SSL certificate is reused when it already exists', () async {
    final plan = await _scan(
      source: _website(websiteSSLID: 3, ssl: true, protocol: 'https'),
      sourceSsl: _ssl(id: 3),
      targetSsls: [_ssl(id: 9)],
    );
    expect(plan.canRun, isTrue);
    expect(plan.targetSslId, 9);
  });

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
