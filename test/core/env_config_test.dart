import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/config/env_config.dart';

void main() {
  setUp(EnvConfig.resetForTesting);
  tearDown(EnvConfig.resetForTesting);

  group('EnvConfig', () {
    test(
      'defaults useMockRepositories to true when uninitialized in tests',
      () {
        expect(EnvConfig.useMockRepositories, isTrue);
        expect(EnvConfig.environment, Environment.dev);
        expect(EnvConfig.baseUrl, 'https://dev-api.example.com');
        expect(EnvConfig.originUrl, 'https://dev-api.example.com');
      },
    );

    test('initialize is one-shot until resetForTesting is called', () {
      EnvConfig.initialize(
        environment: Environment.prod,
        useMocks: false,
        baseUrl: 'https://api.example.com/api/v1/',
      );
      expect(EnvConfig.environment, Environment.prod);
      expect(EnvConfig.useMockRepositories, isFalse);
      expect(EnvConfig.baseUrl, 'https://api.example.com/api/v1');
      expect(EnvConfig.originUrl, 'https://api.example.com');

      // Second call without reset must be ignored.
      EnvConfig.initialize(
        environment: Environment.dev,
        useMocks: true,
        baseUrl: 'https://ignored.example.com',
      );
      expect(EnvConfig.environment, Environment.prod);
      expect(EnvConfig.useMockRepositories, isFalse);
      expect(EnvConfig.baseUrl, 'https://api.example.com/api/v1');

      EnvConfig.resetForTesting();
      expect(EnvConfig.useMockRepositories, isTrue);
      expect(EnvConfig.environment, Environment.dev);
    });

    test(
      'deriveOriginUrl strips paths, query, userinfo, and default ports',
      () {
        expect(
          EnvConfig.deriveOriginUrl('https://api.example.com:443/api/v1?x=1'),
          'https://api.example.com',
        );
        expect(
          EnvConfig.deriveOriginUrl('http://user:pass@example.com:80/api/v1'),
          'http://example.com',
        );
        expect(
          EnvConfig.deriveOriginUrl('https://api.example.com:8443/api/v1/'),
          'https://api.example.com:8443',
        );
        expect(
          EnvConfig.deriveOriginUrl('http://10.0.2.2:8000/api/v1/'),
          'http://10.0.2.2:8000',
        );
        expect(
          EnvConfig.deriveOriginUrl('http://[::1]:8080/api/v1'),
          'http://[::1]:8080',
        );
        expect(
          () => EnvConfig.deriveOriginUrl('not-a-url'),
          throwsFormatException,
        );
      },
    );
  });
}
