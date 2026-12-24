import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/data/services/migration_archive.dart';

void main() {
  test(
    'rewrites website ids and disables ssl without dropping archive entries',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'onedash-migration-archive-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/website.tar.gz');
      await file.writeAsBytes(
        gzip.encode(
          _tar([
            _entry(
              'website.json',
              utf8.encode(
                jsonEncode({
                  'alias': 'example.com',
                  'type': 'runtime',
                  'appInstallId': 5,
                  'runtimeID': 6,
                  'webSiteSSLId': 7,
                  'protocol': 'https',
                  'domains': [
                    {
                      'id': 1,
                      'domain': 'example.com',
                      'port': 443,
                      'ssl': true,
                    },
                  ],
                  'webSiteSSL': {'id': 7, 'primaryDomain': 'example.com'},
                  'dbID': 3,
                  'dbType': '',
                }),
              ),
            ),
            _entry('example.com.conf', utf8.encode('server { listen 443; }')),
          ]),
        ),
      );

      await MigrationArchive.rewriteWebsite(
        file: file,
        appInstallId: 10,
        runtimeId: 11,
        disableSsl: true,
        databaseId: 8,
      );

      final entries = _readTar(gzip.decode(await file.readAsBytes()));
      expect(entries.keys, containsAll(['website.json', 'example.com.conf']));
      expect(
        utf8.decode(entries['example.com.conf']!),
        'server { listen 443; }',
      );
      final website =
          jsonDecode(utf8.decode(entries['website.json']!))
              as Map<String, dynamic>;
      expect(website['appInstallId'], 10);
      expect(website['runtimeID'], 11);
      expect(website['dbID'], 8);
      expect(website['webSiteSSLId'], 0);
      expect(website['protocol'], 'http');
      expect(website.containsKey('webSiteSSL'), isFalse);
      final domains = website['domains'] as List;
      expect((domains.single as Map)['ssl'], isFalse);
    },
  );

  test('keeps ssl metadata when ssl downgrade is disabled', () async {
    final directory = await Directory.systemTemp.createTemp(
      'onedash-migration-archive-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/website.tar.gz');
    await file.writeAsBytes(
      gzip.encode(
        _tar([
          _entry(
            'website.json',
            utf8.encode(
              jsonEncode({
                'alias': 'example.com',
                'type': 'static',
                'appInstallId': 0,
                'runtimeID': 0,
                'webSiteSSLId': 7,
                'protocol': 'https',
              }),
            ),
          ),
        ]),
      ),
    );

    await MigrationArchive.rewriteWebsite(
      file: file,
      appInstallId: 0,
      runtimeId: 0,
      disableSsl: false,
    );

    final entries = _readTar(gzip.decode(await file.readAsBytes()));
    final website =
        jsonDecode(utf8.decode(entries['website.json']!))
            as Map<String, dynamic>;
    expect(website['webSiteSSLId'], 7);
    expect(website['protocol'], 'https');
  });

  test('rewrites the website ssl id to the target certificate', () async {
    final directory = await Directory.systemTemp.createTemp(
      'onedash-migration-archive-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/website.tar.gz');
    await file.writeAsBytes(
      gzip.encode(
        _tar([
          _entry(
            'website.json',
            utf8.encode(
              jsonEncode({
                'alias': 'example.com',
                'type': 'static',
                'appInstallId': 0,
                'runtimeID': 0,
                'webSiteSSLId': 7,
                'protocol': 'https',
              }),
            ),
          ),
        ]),
      ),
    );

    await MigrationArchive.rewriteWebsite(
      file: file,
      appInstallId: 0,
      runtimeId: 0,
      disableSsl: false,
      websiteSslId: 9,
    );

    final entries = _readTar(gzip.decode(await file.readAsBytes()));
    final website =
        jsonDecode(utf8.decode(entries['website.json']!))
            as Map<String, dynamic>;
    expect(website['webSiteSSLId'], 9);
    expect(website['protocol'], 'https');
  });
}

List<int> _tar(List<_TarEntry> entries) {
  final builder = BytesBuilder(copy: false);
  for (final entry in entries) {
    builder.add(_header(entry));
    builder.add(entry.data);
    final padding = (512 - entry.data.length % 512) % 512;
    builder.add(Uint8List(padding));
  }
  builder.add(Uint8List(1024));
  return builder.takeBytes();
}

class _TarEntry {
  const _TarEntry(this.name, this.data);

  final String name;
  final List<int> data;
}

_TarEntry _entry(String name, List<int> data) => _TarEntry(name, data);

List<int> _header(_TarEntry entry) {
  final header = Uint8List(512);
  _write(header, 0, entry.name);
  _write(header, 100, '0000644');
  _write(header, 108, '0000000');
  _write(header, 116, '0000000');
  _write(header, 124, entry.data.length.toRadixString(8).padLeft(11, '0'));
  _write(header, 136, '00000000000');
  for (var i = 148; i < 156; i++) {
    header[i] = 0x20;
  }
  header[156] = 0x30;
  _write(header, 257, 'ustar');
  header[263] = 0x30;
  header[264] = 0x30;
  final checksum = header.fold<int>(0, (sum, byte) => sum + byte);
  _write(header, 148, checksum.toRadixString(8).padLeft(6, '0'));
  header[154] = 0;
  header[155] = 0x20;
  return header;
}

void _write(Uint8List bytes, int offset, String value) {
  for (var i = 0; i < value.length; i++) {
    bytes[offset + i] = value.codeUnitAt(i);
  }
  bytes[offset + value.length] = 0;
}

Map<String, List<int>> _readTar(List<int> tar) {
  final result = <String, List<int>>{};
  var offset = 0;
  while (offset + 512 <= tar.length) {
    final header = tar.sublist(offset, offset + 512);
    if (header.every((byte) => byte == 0)) break;
    final name = _read(header, 0, 100);
    final size = int.parse(_read(header, 124, 12).trim(), radix: 8);
    final dataStart = offset + 512;
    result[name] = tar.sublist(dataStart, dataStart + size);
    offset = dataStart + ((size + 511) ~/ 512) * 512;
  }
  return result;
}

String _read(List<int> bytes, int start, int length) {
  var end = start;
  while (end < start + length && bytes[end] != 0) {
    end++;
  }
  return ascii.decode(bytes.sublist(start, end), allowInvalid: true);
}
