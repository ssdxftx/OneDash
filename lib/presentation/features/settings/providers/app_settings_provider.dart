import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 网络与交互相关的全局设置。
///
/// 外观设置由 `themeControllerProvider` 独立管理，避免网络层依赖 UI 主题。
class AppSettings {
  const AppSettings({
    this.requestTimeoutSeconds = 60,
    this.customHeaders = const {},
    this.hapticsEnabled = true,
    this.listAnimationsEnabled = true,
    this.secureScreenEnabled = false,
  });

  final int requestTimeoutSeconds;
  final Map<String, String> customHeaders;
  final bool hapticsEnabled;
  final bool listAnimationsEnabled;
  final bool secureScreenEnabled;

  AppSettings copyWith({
    int? requestTimeoutSeconds,
    Map<String, String>? customHeaders,
    bool? hapticsEnabled,
    bool? listAnimationsEnabled,
    bool? secureScreenEnabled,
  }) {
    return AppSettings(
      requestTimeoutSeconds:
          requestTimeoutSeconds ?? this.requestTimeoutSeconds,
      customHeaders: customHeaders ?? this.customHeaders,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      listAnimationsEnabled:
          listAnimationsEnabled ?? this.listAnimationsEnabled,
      secureScreenEnabled: secureScreenEnabled ?? this.secureScreenEnabled,
    );
  }
}

final appSettingsControllerProvider =
    AsyncNotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
      name: 'appSettingsControllerProvider',
    );

/// Only the fields the network layer depends on, so toggling haptics or
/// appearance does not rebuild every server's HTTP connection pool.
typedef NetworkSettings = ({int timeoutSeconds, Map<String, String> headers});

final networkSettingsProvider = Provider<NetworkSettings>((ref) {
  final settings = ref.watch(appSettingsControllerProvider).valueOrNull;
  return (
    timeoutSeconds:
        settings?.requestTimeoutSeconds ??
        AppSettingsController.defaultRequestTimeoutSeconds,
    headers: settings?.customHeaders ?? const <String, String>{},
  );
}, name: 'networkSettingsProvider');

class AppSettingsController extends AsyncNotifier<AppSettings> {
  static const defaultRequestTimeoutSeconds = 60;
  static const _timeoutKey = 'settings_request_timeout_seconds';
  static const _headersKey = 'settings_custom_headers';
  static const _hapticsKey = 'settings_haptics_enabled';
  static const _listAnimationsKey = 'settings_list_animations_enabled';
  static const _secureScreenKey = 'settings_secure_screen_enabled';

  @override
  Future<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      requestTimeoutSeconds:
          prefs.getInt(_timeoutKey) ?? defaultRequestTimeoutSeconds,
      customHeaders: _decodeHeaders(prefs.getString(_headersKey)),
      hapticsEnabled: prefs.getBool(_hapticsKey) ?? true,
      listAnimationsEnabled: prefs.getBool(_listAnimationsKey) ?? true,
      secureScreenEnabled: prefs.getBool(_secureScreenKey) ?? false,
    );
  }

  Future<void> setHapticsEnabled(bool value) async {
    final previous = state.valueOrNull;
    if (previous == null) return;
    state = AsyncData(previous.copyWith(hapticsEnabled: value));
    await _persist(previous, (prefs) async {
      if (!await prefs.setBool(_hapticsKey, value)) {
        throw StateError('Failed to persist haptics setting');
      }
    });
  }

  Future<void> setListAnimationsEnabled(bool value) async {
    final previous = state.valueOrNull;
    if (previous == null) return;
    state = AsyncData(previous.copyWith(listAnimationsEnabled: value));
    await _persist(previous, (prefs) async {
      if (!await prefs.setBool(_listAnimationsKey, value)) {
        throw StateError('Failed to persist list animation setting');
      }
    });
  }

  Future<void> setSecureScreenEnabled(bool value) async {
    final previous = state.valueOrNull;
    if (previous == null) return;
    state = AsyncData(previous.copyWith(secureScreenEnabled: value));
    await _persist(previous, (prefs) async {
      if (!await prefs.setBool(_secureScreenKey, value)) {
        throw StateError('Failed to persist secure screen setting');
      }
    });
  }

  Future<void> setRequestTimeoutSeconds(int seconds) async {
    final previous = state.valueOrNull;
    if (previous == null) return;
    state = AsyncData(previous.copyWith(requestTimeoutSeconds: seconds));
    await _persist(previous, (prefs) async {
      if (!await prefs.setInt(_timeoutKey, seconds)) {
        throw StateError('Failed to persist request timeout');
      }
    });
  }

  /// Updates the extra headers attached to every request.
  ///
  /// Headers are persisted as JSON so the UI can edit the complete map without
  /// having to understand the network layer's representation.
  Future<void> setCustomHeaders(Map<String, String> headers) async {
    final previous = state.valueOrNull;
    if (previous == null) return;
    final sanitized = Map<String, String>.unmodifiable({
      for (final entry in headers.entries)
        if (entry.key.trim().isNotEmpty) entry.key.trim(): entry.value.trim(),
    });
    state = AsyncData(previous.copyWith(customHeaders: sanitized));
    await _persist(previous, (prefs) async {
      if (!await prefs.setString(_headersKey, jsonEncode(sanitized))) {
        throw StateError('Failed to persist custom headers');
      }
    });
  }

  Future<void> _persist(
    AppSettings previous,
    Future<void> Function(SharedPreferences prefs) write,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await write(prefs);
    } catch (_) {
      // Keep the in-memory state aligned with disk when persistence fails.
      state = AsyncData(previous);
      rethrow;
    }
  }

  static Map<String, String> _decodeHeaders(String? raw) {
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return decoded.map(
          (key, value) => MapEntry(key.toString(), value.toString()),
        );
      }
    } catch (_) {
      return const {};
    }
    return const {};
  }
}
