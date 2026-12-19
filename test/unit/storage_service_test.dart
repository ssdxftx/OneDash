import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/panel_session.dart';
import 'package:onedash/core/storage/storage_service.dart';
import 'package:onedash/domain/entities/server.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory documents;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    documents = Directory.systemTemp.createTempSync('onedash-storage-');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => documents.path,
        );
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          null,
        );
    if (documents.existsSync()) {
      documents.deleteSync(recursive: true);
    }
  });

  test('deleteServer clears the stored panel session and API key', () async {
    final storage = StorageService();
    await storage.init();
    await storage.saveServer(
      Server()
        ..id = 1
        ..name = 'panel'
        ..host = '127.0.0.1'
        ..port = 1,
    );
    await storage.saveApiKey(1, 'api-key');
    await storage.saveServerMemo(1, 'memo');
    await storage.savePanelSession(
      1,
      const PanelSession(sessionId: 'psession', csrfToken: 'csrf'),
    );

    await storage.deleteServer(1);

    expect(await storage.getServers(), isEmpty);
    expect(await storage.getPanelSession(1), isNull);
    expect(await storage.getApiKey(1), isNull);
    expect(await storage.getServerMemo(1), isEmpty);
    await storage.dispose();
  });

  test(
    'a newly allocated server id does not inherit stale credentials',
    () async {
      final storage = StorageService();
      await storage.init();
      await storage.saveApiKey(1, 'old-key');
      await storage.saveServerMemo(1, 'old-memo');
      await storage.savePanelSession(
        1,
        const PanelSession(sessionId: 'old-session', csrfToken: 'old-csrf'),
      );

      final server = Server()
        ..name = 'new'
        ..host = '127.0.0.1'
        ..port = 1;
      await storage.saveServer(server);

      expect(server.id, 1);
      expect(await storage.getApiKey(1), isNull);
      expect(await storage.getServerMemo(1), isEmpty);
      expect(await storage.getPanelSession(1), isNull);
      await storage.dispose();
    },
  );

  test('a corrupt server file is preserved and does not break reads', () async {
    final storage = StorageService();
    await storage.init();
    File('${documents.path}/servers.json').writeAsStringSync('{broken');

    expect(await storage.getServers(), isEmpty);
    final backups = documents
        .listSync()
        .whereType<File>()
        .where((file) => file.path.contains('.corrupt-'))
        .toList();
    expect(backups, hasLength(1));
    expect(backups.single.readAsStringSync(), '{broken');
    await storage.dispose();
  });

  test('concurrent server saves are serialized and all survive', () async {
    final storage = StorageService();
    await storage.init();
    final first = Server()
      ..name = 'first'
      ..host = '127.0.0.1'
      ..port = 1;
    final second = Server()
      ..name = 'second'
      ..host = '127.0.0.2'
      ..port = 2;

    await Future.wait([storage.saveServer(first), storage.saveServer(second)]);

    final servers = await storage.getServers();
    expect(
      servers.map((server) => server.name),
      containsAll(['first', 'second']),
    );
    expect(servers.map((server) => server.id).toSet(), hasLength(2));
    await storage.dispose();
  });

  test('saveServerWithApiKey stores the server and key together', () async {
    final storage = StorageService();
    await storage.init();
    final server = Server()
      ..name = 'panel'
      ..host = '127.0.0.1'
      ..port = 1;

    await storage.saveServerWithApiKey(server, 'secret-key');

    expect(server.id, 1);
    expect((await storage.getServer(1))?.name, 'panel');
    expect(await storage.getApiKey(1), 'secret-key');
    await storage.dispose();
  });
}
