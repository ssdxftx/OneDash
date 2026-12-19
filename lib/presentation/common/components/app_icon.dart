import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';

/// Resolves an app icon from a raw base64 payload, a data URI or a remote URL,
/// falling back to the first character of [name].
class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.name,
    this.icon,
    this.size = AppTokens.iconBadge,
    this.cacheKey,
    this.iconLoader,
  });

  final String name;
  final String? icon;
  final double size;

  /// Stable key used to deduplicate remote icon requests.
  final String? cacheKey;

  /// Loads binary icon data when [icon] is empty or a relative path.
  final Future<Uint8List> Function()? iconLoader;

  static final LinkedHashMap<String, Uint8List?> _decoded =
      LinkedHashMap<String, Uint8List?>();
  static final LinkedHashMap<String, Future<Uint8List?>> _remote =
      LinkedHashMap<String, Future<Uint8List?>>();
  static final Map<String, int> _failures = <String, int>{};
  static final Map<String, DateTime> _cooldownUntil = <String, DateTime>{};
  static const int _decodeCacheLimit = 128;
  static const int _maxRetries = 2;
  static const Duration _retryCooldown = Duration(seconds: 30);

  String get _initial =>
      name.isEmpty ? '?' : String.fromCharCode(name.runes.first).toUpperCase();

  @override
  Widget build(BuildContext context) {
    final pixelSize = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final resolved = _resolve(context, pixelSize);
    final Widget content;
    if (resolved != null) {
      content = resolved;
    } else if (iconLoader != null) {
      content = FutureBuilder<Uint8List?>(
        future: _remoteIcon(),
        builder: (context, snapshot) {
          final bytes = snapshot.data;
          if (bytes == null || bytes.isEmpty) return _fallback(context);
          return Image.memory(
            bytes,
            fit: BoxFit.cover,
            cacheWidth: pixelSize,
            filterQuality: FilterQuality.medium,
            errorBuilder: (_, _, _) => _fallback(context),
          );
        },
      );
    } else {
      content = _fallback(context);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppTokens.rSm),
      child: SizedBox.square(dimension: size, child: content),
    );
  }

  Future<Uint8List?> _remoteIcon() {
    final iconKey = icon?.trim();
    final key =
        cacheKey ??
        (iconKey == null || iconKey.isEmpty ? name : '$name:$iconKey');
    final existing = _remote[key];
    if (existing != null) {
      // Refresh recency so the cache behaves as an LRU rather than a FIFO.
      _remote.remove(key);
      _remote[key] = existing;
      return existing;
    }
    final blockedUntil = _cooldownUntil[key];
    if (blockedUntil != null) {
      if (DateTime.now().isBefore(blockedUntil)) {
        return Future<Uint8List?>.value(null);
      }
      _cooldownUntil.remove(key);
      _failures.remove(key);
    }
    final completer = Completer<Uint8List?>();
    final future = completer.future;
    _remote[key] = future;
    while (_remote.length > _decodeCacheLimit) {
      final oldest = _remote.keys.first;
      if (oldest == key) break;
      _remote.remove(oldest);
    }
    Future<Uint8List>.sync(iconLoader!)
        .then((bytes) {
          _failures.remove(key);
          _cooldownUntil.remove(key);
          completer.complete(bytes.isEmpty ? null : bytes);
        })
        .catchError((Object _) {
          if (identical(_remote[key], future)) _remote.remove(key);
          final failures = (_failures[key] ?? 0) + 1;
          _failures[key] = failures;
          if (failures >= _maxRetries) {
            _cooldownUntil[key] = DateTime.now().add(_retryCooldown);
          }
          completer.complete(null);
        });
    return future;
  }

  Widget? _resolve(BuildContext context, int pixelSize) {
    final raw = icon?.trim();
    if (raw == null || raw.isEmpty) return null;
    if (raw.startsWith('http://') || raw.startsWith('https://')) {
      return Image.network(
        raw,
        fit: BoxFit.cover,
        cacheWidth: pixelSize,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => _fallback(context),
      );
    }
    final bytes = _decode(raw);
    if (bytes == null || bytes.isEmpty) return null;
    return Image.memory(
      bytes,
      fit: BoxFit.cover,
      cacheWidth: pixelSize,
      filterQuality: FilterQuality.medium,
      errorBuilder: (_, _, _) => _fallback(context),
    );
  }

  Uint8List? _decode(String raw) {
    if (_decoded.containsKey(raw)) {
      final cached = _decoded.remove(raw);
      _decoded[raw] = cached;
      return cached;
    }
    var payload = raw;
    final marker = payload.indexOf('base64,');
    if (marker >= 0) payload = payload.substring(marker + 7);
    Uint8List? bytes;
    try {
      bytes = base64Decode(payload.replaceAll(RegExp(r'\s'), ''));
    } on FormatException {
      bytes = null;
    }
    _decoded.remove(raw);
    _decoded[raw] = bytes;
    while (_decoded.length > _decodeCacheLimit) {
      _decoded.remove(_decoded.keys.first);
    }
    return bytes;
  }

  Widget _fallback(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      color: scheme.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        _initial,
        style: AppTextStyles.titleS.copyWith(color: scheme.onPrimaryContainer),
      ),
    );
  }
}
