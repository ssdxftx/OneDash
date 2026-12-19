import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../network/panel_session.dart';
import '../../domain/entities/server.dart';

part 'storage_service.g.dart';

/// 同步提供 [StorageService] 的实例。
///
/// 必须在 main.dart 中完成初始化并通过 `ProviderScope.overrides` 覆盖此 Provider，
/// 否则任何读取都会抛出 [UnimplementedError]。
@Riverpod(keepAlive: true)
StorageService storageService(Ref ref) {
  throw UnimplementedError('storageServiceProvider 必须在 main.dart 中 override');
}

/// 本地存储：UI 偏好、服务器列表、API Key 与备忘。
///
/// 服务器列表以 JSON 文件保存，API Key 写入系统安全存储。此服务不承担任何
/// 云端或 WebDAV 同步职责。
class StorageService {
  StorageService();

  late final SharedPreferences _prefs;
  late final File _serversFile;
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final StreamController<void> _serversChangedController =
      StreamController<void>.broadcast();
  List<Server>? _serversCache;
  Future<void>? _mutationQueue;
  static const _legacyAllowInsecureConnectionsKey =
      'allow_insecure_connections';
  static const _serversFileName = 'servers.json';
  static const _serverMemoPrefix = 'server_memo_v1_';
  static const _panelSessionPrefix = 'panel_session_v1_';

  Stream<void> get serversChanged => _serversChangedController.stream;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final dir = await getApplicationDocumentsDirectory();
    _serversFile = File('${dir.path}/$_serversFileName');
    await _migrateLegacyAllowInsecureConnections();
  }

  Future<void> dispose() async {
    await _serversChangedController.close();
  }

  Future<void> _migrateLegacyAllowInsecureConnections() async {
    final legacyValue = _prefs.getBool(_legacyAllowInsecureConnectionsKey);
    if (legacyValue != true) return;

    final servers = await _readServers();
    for (final server in servers) {
      server.allowInsecureConnections = true;
    }
    await _writeServers(servers);
    await _prefs.remove(_legacyAllowInsecureConnectionsKey);
  }

  // --- UI State (Shared Preferences) ---

  String? getString(String key) => _prefs.getString(key);

  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  // --- Secure State (Keychain / Keystore) ---

  Future<String?> getSecureString(String key) async {
    return _secureStorage.read(key: key);
  }

  Future<void> setSecureString(String key, String value) async {
    await _secureStorage.write(key: key, value: value);
  }

  Future<void> removeSecureString(String key) async {
    await _secureStorage.delete(key: key);
  }

  // --- Panel Session (Keychain / Keystore) ---

  Future<PanelSession?> getPanelSession(int serverId) async {
    final raw = await _secureStorage.read(key: '$_panelSessionPrefix$serverId');
    return PanelSession.tryParse(raw);
  }

  Future<void> savePanelSession(int serverId, PanelSession session) async {
    await _secureStorage.write(
      key: '$_panelSessionPrefix$serverId',
      value: session.encode(),
    );
  }

  Future<void> clearPanelSession(int serverId) async {
    await _secureStorage.delete(key: '$_panelSessionPrefix$serverId');
  }

  // --- Servers (JSON) ---

  Future<List<Server>> getServers() async {
    final servers = await _readServers();
    servers.sort((a, b) => a.sortIndex.compareTo(b.sortIndex));
    return servers;
  }

  Future<Server?> getServer(int id) async {
    final servers = await _readServers();
    for (final server in servers) {
      if (server.id == id) return server;
    }
    return null;
  }

  Future<void> saveServer(Server server) {
    return _serialize(() => _saveServerUnlocked(server));
  }

  /// Saves the server and its API key as one serialized operation.
  Future<Server> saveServerWithApiKey(Server server, String apiKey) {
    return _serialize(() async {
      await _saveServerUnlocked(server);
      await saveApiKey(server.id, apiKey);
      return server;
    });
  }

  /// Updates a server and optionally its API key as one serialized operation.
  Future<void> updateServer(Server server, {String? apiKey}) {
    return _serialize(() async {
      await _saveServerUnlocked(server);
      if (apiKey != null) {
        await saveApiKey(server.id, apiKey);
      }
    });
  }

  Future<void> _saveServerUnlocked(Server server) async {
    final servers = await _readServers();
    if (server.id <= 0) {
      server.id = _nextServerId(servers);
      // A deleted server's id may be reused. Never inherit credentials or
      // state left behind for the previous owner of that id.
      await deleteApiKey(server.id);
      await deleteServerMemo(server.id);
      await clearPanelSession(server.id);
    }

    final index = servers.indexWhere((item) => item.id == server.id);
    if (index == -1) {
      servers.add(server);
    } else {
      servers[index] = server;
    }
    await _writeServers(servers, notify: true);
  }

  Future<void> deleteServer(int id) {
    return _serialize(() => _deleteServerUnlocked(id));
  }

  Future<void> _deleteServerUnlocked(int id) async {
    final servers = await _readServers();
    final nextServers = servers.where((server) => server.id != id).toList();
    if (nextServers.length == servers.length) return;

    await _writeServers(nextServers, notify: true);
    await deleteApiKey(id);
    await deleteServerMemo(id);
    await clearPanelSession(id);
  }

  /// Persists a new sort order in a single write instead of rewriting the
  /// whole server file once per item.
  Future<void> reorderServers(List<int> orderedIds) {
    return _serialize(() async {
      final servers = await _readServers();
      for (var i = 0; i < orderedIds.length; i++) {
        final index = servers.indexWhere(
          (server) => server.id == orderedIds[i],
        );
        if (index >= 0) {
          servers[index].sortIndex = i;
        }
      }
      await _writeServers(servers, notify: true);
    });
  }

  Future<T> _serialize<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    final previous = _mutationQueue ?? Future<void>.value();
    _mutationQueue = previous.whenComplete(() async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }

  Future<String> getServerMemo(int serverId) async {
    return _prefs.getString('$_serverMemoPrefix$serverId') ?? '';
  }

  Future<void> saveServerMemo(int serverId, String content) async {
    await _prefs.setString('$_serverMemoPrefix$serverId', content);
  }

  Future<void> deleteServerMemo(int serverId) async {
    await _prefs.remove('$_serverMemoPrefix$serverId');
  }

  Future<List<Server>> _readServers() async {
    final cached = _serversCache;
    if (cached != null) return List<Server>.of(cached);
    if (!await _serversFile.exists()) {
      _serversCache = const [];
      return [];
    }

    final content = await _serversFile.readAsString();
    if (content.trim().isEmpty) {
      _serversCache = const [];
      return [];
    }

    final servers = <Server>[];
    try {
      final json = jsonDecode(content);
      if (json is! List) {
        throw const FormatException('servers.json must contain a list');
      }
      for (final item in json.whereType<Map>()) {
        try {
          servers.add(Server.fromJson(Map<String, Object?>.from(item)));
        } catch (_) {
          // 单条记录损坏时跳过该条，避免整个服务器列表不可用。
        }
      }
    } catch (_) {
      // 保留损坏文件的副本，便于用户恢复，同时让其余功能继续可用。
      try {
        final backup = File(
          '${_serversFile.path}.corrupt-${DateTime.now().millisecondsSinceEpoch}',
        );
        await _serversFile.copy(backup.path);
      } catch (_) {
        // 备份失败不能阻止应用继续运行。
      }
      servers.clear();
    }
    _serversCache = servers;
    return List<Server>.of(servers);
  }

  Future<void> _writeServers(
    List<Server> servers, {
    bool notify = false,
  }) async {
    if (!await _serversFile.parent.exists()) {
      await _serversFile.parent.create(recursive: true);
    }

    final content = const JsonEncoder.withIndent(
      '  ',
    ).convert(servers.map((server) => server.toJson()).toList());

    final tmpFile = File('${_serversFile.path}.tmp');
    await tmpFile.writeAsString('$content\n', flush: true);
    await tmpFile.rename(_serversFile.path);
    _serversCache = List<Server>.of(servers);
    if (notify) {
      _serversChangedController.add(null);
    }
  }

  int _nextServerId(List<Server> servers) {
    var maxId = 0;
    for (final server in servers) {
      if (server.id > maxId) maxId = server.id;
    }
    return maxId + 1;
  }

  // --- API Keys (Secure Storage) ---

  String _apiKeyKey(int id) => 'api_key_$id';

  Future<void> saveApiKey(int id, String apiKey) async {
    await _secureStorage.write(key: _apiKeyKey(id), value: apiKey);
  }

  Future<String?> getApiKey(int id) => _secureStorage.read(key: _apiKeyKey(id));

  Future<void> deleteApiKey(int id) async {
    await _secureStorage.delete(key: _apiKeyKey(id));
  }
}
