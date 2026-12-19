import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/domain/entities/server.dart';

void main() {
  test('baseUrl brackets bare and bracketed IPv6 hosts', () {
    final bare = Server()
      ..host = '2001:db8::1'
      ..port = 9443
      ..isHttps = true;
    expect(bare.baseUrl.toString(), 'https://[2001:db8::1]:9443');

    final bracketed = Server()
      ..host = '[2001:db8::1]'
      ..port = 9443
      ..isHttps = true;
    expect(bracketed.baseUrl.toString(), 'https://[2001:db8::1]:9443');
  });

  test('baseUrl keeps hostnames unchanged', () {
    final server = Server()
      ..host = 'panel.example.com'
      ..port = 8080;
    expect(server.baseUrl.toString(), 'http://panel.example.com:8080');
  });
}
