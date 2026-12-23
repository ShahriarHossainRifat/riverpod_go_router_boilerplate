import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_go_router_boilerplate/core/constants/storage_keys.dart';
import 'package:riverpod_go_router_boilerplate/core/network/dio_provider.dart';
import 'package:riverpod_go_router_boilerplate/core/network/interceptors.dart';
import 'package:riverpod_go_router_boilerplate/core/storage/secure_storage.dart';

import '../helpers/mocks.dart';

class _FnAdapter implements HttpClientAdapter {
  new(this._fn);

  final Future<ResponseBody> Function(RequestOptions options) _fn;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => _fn(options);

  @override
  void close({bool force = false}) {}
}

void main() {
  group('AuthInterceptor', () {
    late MockFlutterSecureStorage mockStorage;
    late String? storedAccessToken;
    late String? storedRefreshToken;

    setUp(() {
      mockStorage = MockFlutterSecureStorage();
      storedAccessToken = 'expired_token';
      storedRefreshToken = 'valid_refresh';

      when(
        () => mockStorage.read(
          key: any(named: 'key'),
          iOptions: any(named: 'iOptions'),
          aOptions: any(named: 'aOptions'),
          lOptions: any(named: 'lOptions'),
          webOptions: any(named: 'webOptions'),
          mOptions: any(named: 'mOptions'),
          wOptions: any(named: 'wOptions'),
        ),
      ).thenAnswer((invocation) async {
        final key = invocation.namedArguments[#key] as String;
        if (key == StorageKeys.accessToken) return storedAccessToken;
        if (key == StorageKeys.refreshToken) return storedRefreshToken;
        return null;
      });

      when(
        () => mockStorage.write(
          key: any(named: 'key'),
          value: any(named: 'value'),
          iOptions: any(named: 'iOptions'),
          aOptions: any(named: 'aOptions'),
          lOptions: any(named: 'lOptions'),
          webOptions: any(named: 'webOptions'),
          mOptions: any(named: 'mOptions'),
          wOptions: any(named: 'wOptions'),
        ),
      ).thenAnswer((invocation) async {
        final key = invocation.namedArguments[#key] as String;
        final value = invocation.namedArguments[#value] as String?;
        if (key == StorageKeys.accessToken) storedAccessToken = value;
        if (key == StorageKeys.refreshToken) storedRefreshToken = value;
      });

      when(
        () => mockStorage.delete(
          key: any(named: 'key'),
          iOptions: any(named: 'iOptions'),
          aOptions: any(named: 'aOptions'),
          lOptions: any(named: 'lOptions'),
          webOptions: any(named: 'webOptions'),
          mOptions: any(named: 'mOptions'),
          wOptions: any(named: 'wOptions'),
        ),
      ).thenAnswer((invocation) async {
        final key = invocation.namedArguments[#key] as String;
        if (key == StorageKeys.accessToken) storedAccessToken = null;
        if (key == StorageKeys.refreshToken) storedRefreshToken = null;
      });
    });

    test(
      'coalesces concurrent 401s into a single refresh and retries once',
      () async {
        var refreshCalls = 0;

        final adapter = _FnAdapter((options) async {
          final auth = options.headers['Authorization'] as String?;
          if (auth == 'Bearer fresh_token') {
            return ResponseBody.fromString(
              jsonEncode({'ok': true}),
              200,
              headers: {
                Headers.contentTypeHeader: [Headers.jsonContentType],
              },
            );
          }
          return ResponseBody.fromString(
            jsonEncode({'error': 'unauthorized'}),
            401,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        final retryDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
          ..httpClientAdapter = adapter;
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
          ..httpClientAdapter = adapter;

        final container = ProviderContainer(
          overrides: [secureStorageProvider.overrideWithValue(mockStorage)],
        );
        addTearDown(container.dispose);

        // Attach interceptor using a provider ref.
        final interceptorProvider = Provider<AuthInterceptor>((ref) {
          return AuthInterceptor(
            ref,
            retryDio: retryDio,
            onRefreshToken: (refreshToken, saveTokens) async {
              refreshCalls++;
              await Future<void>.delayed(const Duration(milliseconds: 20));
              await saveTokens('fresh_token', 'fresh_refresh');
              return true;
            },
          );
        });
        dio.interceptors.add(container.read(interceptorProvider));

        final responses = await Future.wait([
          dio.get<Object?>('/a'),
          dio.get<Object?>('/b'),
          dio.get<Object?>('/c'),
        ]);

        expect(refreshCalls, 1);
        expect(responses.every((r) => r.statusCode == 200), isTrue);
      },
    );

    test('fires onTokenRotated once per single-flight refresh and bumps accessTokenVersionProvider', () async {
      var rotatedCalls = 0;

      final adapter = _FnAdapter((options) async {
        final auth = options.headers['Authorization'] as String?;
        if (auth == 'Bearer rotated_token') {
          return ResponseBody.fromString(
            jsonEncode({'ok': true}),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        }
        return ResponseBody.fromString('unauthorized', 401);
      });

      final retryDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
        ..httpClientAdapter = adapter;
      final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
        ..httpClientAdapter = adapter;

      final container = ProviderContainer(
        overrides: [secureStorageProvider.overrideWithValue(mockStorage)],
      );
      addTearDown(container.dispose);

      expect(container.read(accessTokenVersionProvider), 0);

      final interceptorProvider = Provider<AuthInterceptor>((ref) {
        return AuthInterceptor(
          ref,
          retryDio: retryDio,
          onRefreshToken: (_, saveTokens) async {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            await saveTokens('rotated_token', 'rotated_refresh');
            return true;
          },
          onTokenRotated: () {
            rotatedCalls++;
            ref.read(accessTokenVersionProvider.notifier).bump();
          },
        );
      });
      dio.interceptors.add(container.read(interceptorProvider));

      await Future.wait([
        dio.get<Object?>('/one'),
        dio.get<Object?>('/two'),
        dio.get<Object?>('/three'),
      ]);

      expect(rotatedCalls, 1);
      expect(container.read(accessTokenVersionProvider), 1);
    });

    test(
      'clears tokens and invokes onAuthFailure when refresh fails',
      () async {
        var authFailureCalled = false;

        final adapter = _FnAdapter(
          (_) async => ResponseBody.fromString('unauthorized', 401),
        );
        final retryDio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
          ..httpClientAdapter = adapter;
        final dio = Dio(BaseOptions(baseUrl: 'https://api.example.com'))
          ..httpClientAdapter = adapter;

        final container = ProviderContainer(
          overrides: [secureStorageProvider.overrideWithValue(mockStorage)],
        );
        addTearDown(container.dispose);

        final interceptorProvider = Provider<AuthInterceptor>((ref) {
          return AuthInterceptor(
            ref,
            retryDio: retryDio,
            onRefreshToken: (_, _) async => false,
            onAuthFailure: () {
              authFailureCalled = true;
            },
          );
        });
        dio.interceptors.add(container.read(interceptorProvider));

        await expectLater(
          () => dio.get<Object?>('/protected'),
          throwsA(isA<DioException>()),
        );

        expect(authFailureCalled, isTrue);
        expect(storedAccessToken, isNull);
        expect(storedRefreshToken, isNull);
      },
    );
  });

  group('LoggingInterceptor.redact', () {
    test('redacts nested sensitive keys while preserving safe fields', () {
      final redacted =
          LoggingInterceptor.redact({
                'email': 'ada@example.com',
                'password': 'super-secret-password',
                'tokens': {
                  'access_token': 'jwt_abc',
                  'refresh_token': 'ref_xyz',
                  'expires_in': 3600,
                },
                'items': [
                  {'Authorization': 'Bearer secret', 'title': 'ok'},
                ],
              })!
              as Map<Object?, Object?>;

      expect(redacted['email'], 'ada@example.com');
      expect(redacted['password'], LoggingInterceptor.redactedValue);

      final tokens = redacted['tokens']! as Map<Object?, Object?>;
      expect(tokens['access_token'], LoggingInterceptor.redactedValue);
      expect(tokens['refresh_token'], LoggingInterceptor.redactedValue);
      expect(tokens['expires_in'], 3600);

      final items = redacted['items']! as List<Object?>;
      final firstItem = items.first! as Map<Object?, Object?>;
      expect(firstItem['Authorization'], LoggingInterceptor.redactedValue);
      expect(firstItem['title'], 'ok');
    });
  });
}
