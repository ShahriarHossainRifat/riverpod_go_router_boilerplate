import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/result/result.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/riverpod_policy.dart';

void main() {
  group('appProviderRetry', () {
    test('bounds transient retries to maxProviderRetries', () {
      final err = NetworkException.timeout();

      expect(appProviderRetry(0, err), isNotNull);
      expect(appProviderRetry(1, err), isNotNull);
      expect(appProviderRetry(maxProviderRetries, err), isNull);
    });

    test('never retries AuthException, ValidationException, Error, or 4xx', () {
      expect(appProviderRetry(0, AuthException.invalidCredentials()), isNull);
      expect(
        appProviderRetry(0, const ValidationException(message: 'bad')),
        isNull,
      );
      expect(appProviderRetry(0, StateError('programming bug')), isNull);
      expect(appProviderRetry(0, NetworkException.unauthorized()), isNull);
      expect(
        appProviderRetry(
          0,
          const NetworkException(message: 'not found', statusCode: 404),
        ),
        isNull,
      );
    });

    test('retries 5xx server errors up to limit', () {
      final serverErr = NetworkException.serverError(503);

      expect(appProviderRetry(0, serverErr), const Duration(milliseconds: 500));
      expect(
        appProviderRetry(1, serverErr),
        const Duration(milliseconds: 1500),
      );
      expect(appProviderRetry(2, serverErr), isNull);
    });
  });
}
