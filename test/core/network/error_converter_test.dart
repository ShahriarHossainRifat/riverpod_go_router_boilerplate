import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/network/api_error_envelope.dart';
import 'package:riverpod_go_router_boilerplate/core/network/error_converter.dart';

void main() {
  group('ApiErrorEnvelope.tryParse', () {
    test('parses detail, error_code, and retry_after_seconds', () {
      final envelope = ApiErrorEnvelope.tryParse({
        'detail': 'Please wait before retrying.',
        'error_code': 'rate_limited_custom',
        'retry_after_seconds': 45,
      })!;

      expect(envelope.detail, 'Please wait before retrying.');
      expect(envelope.errorCode, 'rate_limited_custom');
      expect(envelope.retryAfterSeconds, 45);
      expect(envelope.primaryMessage, 'Please wait before retrying.');
      expect(envelope.fieldErrors, isEmpty);
    });

    test('parses field validation maps and joins primaryMessage', () {
      final envelope = ApiErrorEnvelope.tryParse({
        'email': ['Enter a valid email address.'],
        'password': ['Too short.'],
      })!;

      expect(envelope.detail, isNull);
      expect(envelope.errorCode, isNull);
      expect(envelope.fieldErrors, {
        'email': ['Enter a valid email address.'],
        'password': ['Too short.'],
      });
      expect(
        envelope.primaryMessage,
        'Enter a valid email address., Too short.',
      );
    });

    test('accepts Map<String, String> and returns null for empty/non-maps', () {
      final parsed = ApiErrorEnvelope.tryParse(<String, String>{
        'detail': 'Bad input',
      })!;
      expect(parsed.detail, 'Bad input');

      expect(ApiErrorEnvelope.tryParse(null), isNull);
      expect(ApiErrorEnvelope.tryParse('raw error'), isNull);
      expect(ApiErrorEnvelope.tryParse(<String, dynamic>{}), isNull);
      expect(
        ApiErrorEnvelope.tryParse({'detail': 123, 'error_code': true}),
        isNull,
      );
    });
  });

  group('DefaultErrorConverter', () {
    const converter = DefaultErrorConverter();

    test('preserves error_code, retryAfterSeconds, and fieldErrors', () {
      final conflict = converter.convertDioException(
        DioException(
          requestOptions: RequestOptions(path: '/items'),
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: RequestOptions(path: '/items'),
            statusCode: 403,
            data: {
              'detail': 'Feature unavailable.',
              'error_code': 'feature_disabled',
            },
          ),
        ),
        StackTrace.current,
      );
      expect(conflict.statusCode, 403);
      expect(conflict.code, 'feature_disabled');
      expect(conflict.apiErrorCode, 'feature_disabled');
      expect(conflict.message, 'Feature unavailable.');

      final plainForbidden = converter.mapStatusCode(403, {
        'detail': 'No permission.',
      }, StackTrace.current);
      expect(plainForbidden.code, 'FORBIDDEN');
      expect(plainForbidden.apiErrorCode, isNull);

      final conflict409 = converter.mapStatusCode(
        409,
        null,
        StackTrace.current,
      );
      expect(conflict409.code, 'CONFLICT');
      expect(conflict409.message, 'Conflict');

      final validation = converter.mapStatusCode(400, {
        'email': ['Already in use.'],
      }, StackTrace.current);
      expect(validation.message, 'Already in use.');
      expect(validation.fieldErrors, {
        'email': ['Already in use.'],
      });
    });

    test(
      'parses HTTP Retry-After header when body omits retry_after_seconds',
      () {
        final req = RequestOptions(path: '/submit');

        final secondsErr = converter.convertDioException(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: req,
              statusCode: 429,
              data: {'detail': 'Slow down.'},
              headers: Headers.fromMap({
                HttpHeaders.retryAfterHeader: ['30'],
              }),
            ),
          ),
          StackTrace.current,
        );
        expect(secondsErr.retryAfterSeconds, 30);

        final futureHttpDate = HttpDate.format(
          DateTime.now().toUtc().add(const Duration(seconds: 60)),
        );
        final dateErr = converter.convertDioException(
          DioException(
            requestOptions: req,
            type: DioExceptionType.badResponse,
            response: Response(
              requestOptions: req,
              statusCode: 429,
              data: {'detail': 'Slow down.'},
              headers: Headers.fromMap({
                HttpHeaders.retryAfterHeader: [futureHttpDate],
              }),
            ),
          ),
          StackTrace.current,
        );
        expect(dateErr.retryAfterSeconds, isNotNull);
        expect(dateErr.retryAfterSeconds, inInclusiveRange(50, 62));
      },
    );

    test('extractErrorMessage safely handles non-String fields', () {
      expect(converter.extractErrorMessage({'message': 42}), isNull);
      expect(
        converter.extractErrorMessage({
          'error': ['bad'],
        }),
        isNull,
      );
      expect(
        converter.extractErrorMessage(<String, String>{'message': 'Oops'}),
        'Oops',
      );
    });

    test('prefers top-level message/error/detail over metadata fields', () {
      expect(
        converter.extractErrorMessage({
          'message': 'Invalid login',
          'path': '/auth/login',
          'request_id': 'req_123',
          'extra_info': 'debug',
        }),
        'Invalid login',
      );

      final httpError = converter.mapStatusCode(400, {
        'detail': 'Bad payload',
        'error_code': 'NO_CONNECTION',
      }, StackTrace.current);
      expect(httpError.isNoConnection, isFalse);
    });

    test('maps Cronet, DNS, socket, and handshake errors on unknown type to noConnection', () {
      final req = RequestOptions(path: '/data');

      for (final message in const [
        'CronetException: net::ERR_INTERNET_DISCONNECTED',
        'CronetException: net::ERR_NAME_NOT_RESOLVED',
        'CronetException: net::ERR_NETWORK_CHANGED',
        'CronetException: net::ERR_ADDRESS_UNREACHABLE',
        'Failed host lookup: api.example.com',
        'Connection refused',
      ]) {
        final converted = converter.convertDioException(
          DioException(requestOptions: req, message: message),
          StackTrace.current,
        );
        expect(
          converted.isNoConnection,
          isTrue,
          reason: 'Expected isNoConnection for "$message"',
        );
      }

      expect(
        converter
            .convertDioException(
              DioException(
                requestOptions: req,
                error: const SocketException('Network is unreachable'),
              ),
              StackTrace.current,
            )
            .isNoConnection,
        isTrue,
      );

      expect(
        converter
            .convertDioException(
              DioException(
                requestOptions: req,
                error: const HandshakeException('Connection terminated'),
              ),
              StackTrace.current,
            )
            .isNoConnection,
        isTrue,
      );
    });
  });
}
