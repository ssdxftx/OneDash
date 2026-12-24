import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class MigrationArchiveException implements Exception {
  const MigrationArchiveException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Minimal tar.gz editor for migration archives.
///
/// 1Panel website backups store `website.json` in a gzip-compressed tar.
/// Restoring across panels needs to rewrite the IDs in that file before the
/// target panel checks or consumes it. Only the small standard-tar subset
/// produced by 1Panel is handled; all unrelated entries are preserved.
class MigrationArchive {
  const MigrationArchive._();

  static Future<void> rewriteWebsite({
    required File file,
    required int appInstallId,
    required int runtimeId,
    required bool disableSsl,
    int databaseId = 0,
    int webSiteGroupId = 0,
    int websiteSslId = 0,
    int parentWebsiteId = 0,
  }) async {
    final compressed = await file.readAsBytes();
    final tar = gzip.decode(compressed);
    var replaced = false;
    for (var offset = 0; offset + 512 <= tar.length; offset += 512) {
      final header = tar.sublist(offset, offset + 512);
      if (_isZero(header)) break;
      final name = _readAscii(header, 0, 100);
      final size = _readSize(header, 124, 12);
      final dataStart = offset + 512;
      final dataEnd = dataStart + size;
      if (dataEnd > tar.length) {
        throw const MigrationArchiveException('Invalid tar entry size.');
      }
      if (name == 'website.json' || name == './website.json') {
        final payload = jsonDecode(
          utf8.decode(tar.sublist(dataStart, dataEnd)),
        );
        if (payload is! Map<String, dynamic>) {
          throw const MigrationArchiveException(
            'website.json is not an object.',
          );
        }
        payload['appInstallId'] = appInstallId;
        payload['runtimeID'] = runtimeId;
        if (databaseId > 0) {
          payload['dbID'] = databaseId;
        }
        if (webSiteGroupId > 0) {
          payload['webSiteGroupId'] = webSiteGroupId;
        }
        if (parentWebsiteId > 0) {
          payload['parentWebsiteID'] = parentWebsiteId;
        }
        if (websiteSslId > 0 && !disableSsl) {
          payload['webSiteSSLId'] = websiteSslId;
        }
        if (disableSsl) {
          payload['webSiteSSLId'] = 0;
          payload['protocol'] = 'http';
          payload['httpConfig'] = 'HTTPAlso';
          final domains = payload['domains'];
          if (domains is List) {
            for (final domain in domains.whereType<Map>()) {
              domain['ssl'] = false;
            }
          }
          payload.remove('webSiteSSL');
        }
        final replacement = utf8.encode(jsonEncode(payload));
        final newHeader = _replaceEntry(header, replacement.length);
        final builder = BytesBuilder(copy: false)
          ..add(newHeader)
          ..add(replacement)
          ..add(Uint8List(_padLength(replacement.length)));
        final rest = tar.sublist(_paddedEnd(dataStart, size));
        final result = BytesBuilder(copy: false)
          ..add(tar.sublist(0, offset))
          ..add(builder.takeBytes())
          ..add(rest);
        await file.writeAsBytes(gzip.encode(result.takeBytes()), flush: true);
        replaced = true;
        break;
      }
      offset = _paddedEnd(dataStart, size) - 512;
    }
    if (!replaced) {
      throw const MigrationArchiveException(
        'The website backup does not contain website.json.',
      );
    }
  }

  static int _paddedEnd(int dataStart, int size) {
    return dataStart + ((size + 511) ~/ 512) * 512;
  }

  static int _padLength(int size) {
    final remainder = size % 512;
    return remainder == 0 ? 0 : 512 - remainder;
  }

  static List<int> _replaceEntry(List<int> header, int size) {
    final result = List<int>.from(header);
    _writeSize(result, size);
    result[156] = 0x30; // regular file
    for (var i = 148; i < 156; i++) {
      result[i] = 0x20;
    }
    var sum = 0;
    for (final byte in result) {
      sum += byte;
    }
    final checksum = sum.toRadixString(8).padLeft(6, '0');
    for (var i = 0; i < 6; i++) {
      result[148 + i] = checksum.codeUnitAt(i);
    }
    result[154] = 0;
    result[155] = 0x20;
    return result;
  }

  static void _writeSize(List<int> header, int size) {
    final value = size.toRadixString(8).padLeft(11, '0');
    for (var i = 0; i < 11; i++) {
      header[124 + i] = value.codeUnitAt(i);
    }
    header[135] = 0;
  }

  static int _readSize(List<int> bytes, int start, int length) {
    final value = _readAscii(bytes, start, length).trim();
    if (value.isEmpty) return 0;
    return int.parse(value, radix: 8);
  }

  static String _readAscii(List<int> bytes, int start, int length) {
    final end = (start + length).clamp(0, bytes.length);
    var valueEnd = start;
    while (valueEnd < end && bytes[valueEnd] != 0) {
      valueEnd++;
    }
    return ascii.decode(bytes.sublist(start, valueEnd), allowInvalid: true);
  }

  static bool _isZero(List<int> bytes) {
    for (final byte in bytes) {
      if (byte != 0) return false;
    }
    return true;
  }
  /// Rewrites Compose backup metadata so recovery uses the target panel's
  /// default Compose directory instead of the source panel's absolute path.
  static Future<void> rewriteCompose({required File file}) async {
    final compressed = await file.readAsBytes();
    final tar = gzip.decode(compressed);
    var replaced = false;
    for (var offset = 0; offset + 512 <= tar.length; offset += 512) {
      final header = tar.sublist(offset, offset + 512);
      if (_isZero(header)) break;
      final name = _readAscii(header, 0, 100);
      final size = _readSize(header, 124, 12);
      final dataStart = offset + 512;
      final dataEnd = dataStart + size;
      if (dataEnd > tar.length) {
        throw const MigrationArchiveException('Invalid tar entry size.');
      }
      if (name == 'compose_meta.json' || name == './compose_meta.json') {
        final payload = jsonDecode(
          utf8.decode(tar.sublist(dataStart, dataEnd)),
        );
        if (payload is! Map<String, dynamic>) {
          throw const MigrationArchiveException(
            'compose_meta.json is not an object.',
          );
        }
        payload['composePath'] = '';
        final replacement = utf8.encode(jsonEncode(payload));
        final newHeader = _replaceEntry(header, replacement.length);
        final builder = BytesBuilder(copy: false)
          ..add(newHeader)
          ..add(replacement)
          ..add(Uint8List(_padLength(replacement.length)));
        final rest = tar.sublist(_paddedEnd(dataStart, size));
        final result = BytesBuilder(copy: false)
          ..add(tar.sublist(0, offset))
          ..add(builder.takeBytes())
          ..add(rest);
        await file.writeAsBytes(gzip.encode(result.takeBytes()), flush: true);
        replaced = true;
        break;
      }
      offset = _paddedEnd(dataStart, size) - 512;
    }
    if (!replaced) {
      throw const MigrationArchiveException(
        'The Compose backup does not contain compose_meta.json.',
      );
    }
  }

}
