import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/network/api_client.dart';
import 'package:riverpod_go_router_boilerplate/core/result/result.dart';

class _StubHttpClientAdapter implements HttpClientAdapter {
  new(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    return _handler(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('ApiClient', () {
    test('decodes nullable return types instead of discarding body', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
        ..httpClientAdapter = _StubHttpClientAdapter(
          (_) => ResponseBody.fromString(
            jsonEncode({'name': 'Ada'}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          ),
        );

      final client = ApiClient(dio);
      final result = await client.get<String?>(
        '/profile',
        decode: (json) => (json! as Map<String, dynamic>)['name'] as String?,
      );

      expect(result.isSuccess, isTrue);
      expect(result.dataOrNull, 'Ada');
    });

    test('postNoContent returns Success(null) on 204', () async {
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
        ..httpClientAdapter = _StubHttpClientAdapter(
          (_) => ResponseBody.fromString('', 204),
        );

      final client = ApiClient(dio);
      final result = await client.postNoContent('/auth/logout');

      expect(result.isSuccess, isTrue);
    });

    test(
      'converts TypeError during decode into Failure instead of throwing',
      () async {
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
          ..httpClientAdapter = _StubHttpClientAdapter(
            (_) => ResponseBody.fromString(
              jsonEncode({'unexpected': 123}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            ),
          );

        final client = ApiClient(dio);
        final result = await client.get<String>(
          '/profile',
          decode: (json) => (json! as Map<String, dynamic>)['name'] as String,
        );

        expect(result.isFailure, isTrue);
        expect(result.errorOrNull, isA<UnexpectedException>());
      },
    );
  });
}
