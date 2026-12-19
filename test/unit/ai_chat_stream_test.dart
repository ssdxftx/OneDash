import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/dio_client.dart';
import 'package:onedash/data/api/ai_api.dart';

class _ChunkedStreamAdapter implements HttpClientAdapter {
  _ChunkedStreamAdapter(this.chunks);

  final List<List<int>> chunks;
  CancelToken? lastCancelToken;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    lastCancelToken = options.cancelToken;
    return ResponseBody(
      Stream<Uint8List>.fromIterable(chunks.map(Uint8List.fromList)),
      200,
      headers: {
        Headers.contentTypeHeader: ['text/event-stream'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('chatAccount preserves UTF-8 characters split across chunks', () async {
    const event = 'data: {"choices":[{"delta":{"content":"你好"}}]}\n\n';
    final bytes = utf8.encode(event);
    // Split inside the first three-byte Chinese character ("你" = E4 BD A0).
    final firstChinese = bytes.indexOf(0xE4);
    expect(firstChinese, greaterThan(0));
    final split = firstChinese + 1;

    final client = DioClient(
      baseUrl: 'http://127.0.0.1:1',
      apiKey: 'key',
      userAgent: 'test',
    );
    addTearDown(client.dispose);
    client.raw.httpClientAdapter = _ChunkedStreamAdapter([
      bytes.sublist(0, split),
      bytes.sublist(split),
    ]);

    final deltas = await AiApi(client)
        .chatAccount(
          id: 1,
          model: 'test-model',
          messages: const [
            {'role': 'user', 'content': 'hi'},
          ],
        )
        .toList();

    expect(deltas.join(), '你好');
    expect(deltas.join(), isNot(contains('�')));
  });

  test('chatAccount forwards the cancel token to the HTTP request', () async {
    final adapter = _ChunkedStreamAdapter([
      utf8.encode('data: {"choices":[{"delta":{"content":"ok"}}]}\n\n'),
    ]);
    final client = DioClient(
      baseUrl: 'http://127.0.0.1:1',
      apiKey: 'key',
      userAgent: 'test',
    );
    addTearDown(client.dispose);
    client.raw.httpClientAdapter = adapter;
    final token = CancelToken();

    await AiApi(client)
        .chatAccount(
          id: 1,
          model: 'test-model',
          messages: const [
            {'role': 'user', 'content': 'hi'},
          ],
          cancelToken: token,
        )
        .toList();

    expect(adapter.lastCancelToken, same(token));
  });
}
