import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/config/env_config.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';

void main() {
  tearDown(EnvConfig.resetForTesting);

  group('MediaUrlResolver', () {
    test('returns null for null or whitespace-only inputs', () {
      expect(MediaUrlResolver.resolve(null), isNull);
      expect(MediaUrlResolver.resolve(''), isNull);
      expect(MediaUrlResolver.resolve('   \t\n '), isNull);
    });

    test('returns absolute http/https URLs unchanged', () {
      const cdn = 'https://cdn.example.com/images/avatar.jpg';
      const insecure = 'http://cdn.example.com/avatar.png';

      expect(MediaUrlResolver.resolve(cdn), cdn);
      expect(MediaUrlResolver.resolve('  $cdn  '), cdn);
      expect(MediaUrlResolver.resolve(insecure), insecure);
    });

    test('resolves protocol-relative URLs using origin scheme', () {
      expect(
        MediaUrlResolver.resolve(
          '//cdn.example.com/images/item.jpg',
          originUrl: 'https://api.example.com',
        ),
        'https://cdn.example.com/images/item.jpg',
      );
      expect(
        MediaUrlResolver.resolve(
          '//cdn.example.com/images/item.jpg',
          originUrl: 'http://10.0.2.2:8000/api/v1',
        ),
        'http://cdn.example.com/images/item.jpg',
      );
    });

    test(
      'resolves relative paths with or without leading slash against origin',
      () {
        expect(
          MediaUrlResolver.resolve(
            '/media/avatars/user.png',
            originUrl: 'https://api.example.com',
          ),
          'https://api.example.com/media/avatars/user.png',
        );
        expect(
          MediaUrlResolver.resolve(
            'media/avatars/user.png',
            originUrl: 'https://api.example.com/api/v1/',
          ),
          'https://api.example.com/media/avatars/user.png',
        );
      },
    );

    test('strips /api/v1 path from EnvConfig.originUrl', () {
      EnvConfig.initialize(
        environment: Environment.dev,
        baseUrl: 'https://api.example.com/api/v1/',
      );

      expect(EnvConfig.originUrl, 'https://api.example.com');
      expect(
        MediaUrlResolver.resolve('/media/logo.webp'),
        'https://api.example.com/media/logo.webp',
      );
    });

    test('preserves non-HTTP explicit URI schemes unchanged', () {
      const dataUri = 'data:image/png;base64,iVBORw0KGgo=';
      const contentUri = 'content://media/external/images/42';
      expect(MediaUrlResolver.resolve(dataUri), dataUri);
      expect(MediaUrlResolver.resolve(contentUri), contentUri);
    });
  });
}
