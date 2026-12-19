import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onedash/core/network/api_response_parser.dart';
import 'package:onedash/core/network/network_exceptions.dart';
import 'package:onedash/data/dto/common/page_result.dart';

Response<dynamic> _response(Object? data) {
  return Response<dynamic>(
    requestOptions: RequestOptions(path: '/test'),
    data: {'code': 200, 'data': data},
  );
}

void main() {
  test('list treats a null data field as an empty list', () {
    expect(
      ApiResponseParser.list<int>(
        _response(null),
        (json) => json['value'] as int,
      ),
      isEmpty,
    );
  });

  test('primitiveList rejects elements of the wrong type', () {
    expect(
      () => ApiResponseParser.primitiveList<String>(_response(['a', 1])),
      throwsA(isA<ApiFormatException>()),
    );
  });

  test('PageResult accepts numeric totals and object maps', () {
    final page = PageResult<int>.fromJson({
      'total': 2.0,
      'items': [
        {'value': 1},
        <String, dynamic>{'value': 2},
      ],
    }, (json) => json['value'] as int);
    expect(page.total, 2);
    expect(page.items, [1, 2]);
  });
}
