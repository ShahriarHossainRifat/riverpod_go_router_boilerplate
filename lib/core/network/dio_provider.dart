import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:native_dio_adapter/native_dio_adapter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/config/env_config.dart';
import 'package:riverpod_go_router_boilerplate/core/constants/app_constants.dart';
import 'package:riverpod_go_router_boilerplate/core/network/interceptors.dart';

part 'dio_provider.g.dart';

/// Optional hook for wiring backend token refresh without coupling `core/`
/// to feature-layer auth implementations.
@Riverpod(keepAlive: true)
TokenRefreshCallback? tokenRefreshCallback(Ref ref) => null;

/// Optional hook invoked when token refresh fails permanently.
@Riverpod(keepAlive: true)
OnAuthFailureCallback? onAuthFailureCallback(Ref ref) => null;

/// Monotonic counter incremented once whenever [AuthInterceptor] persists a
/// rotated access token after a single-flight refresh.
///
/// Downstream listeners (such as realtime clients) can listen to this counter
/// to reconnect with the rotated credential without coupling `core/` to
/// feature code. Do NOT `ref.watch` this inside [dio].
@Riverpod(keepAlive: true)
class AccessTokenVersion extends _$AccessTokenVersion {
  @override
  int build() => 0;

  /// Signals that a rotated access token has been written to secure storage.
  void bump() => state = state + 1;
}

/// Provider for the main [Dio] HTTP client.
///
/// Uses native platform adapters in release mode:
/// - Android: Cronet (HTTP/3, QUIC, Brotli compression)
/// - iOS/macOS: NSURLSession (HTTP/3, system proxy support)
@Riverpod(keepAlive: true)
Dio dio(Ref ref) {
  final baseOptions = BaseOptions(
    baseUrl: EnvConfig.baseUrl,
    connectTimeout: AppConstants.connectTimeout,
    receiveTimeout: AppConstants.receiveTimeout,
    sendTimeout: AppConstants.sendTimeout,
    headers: const {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(baseOptions);
  final retryDio = Dio(baseOptions);

  if (kReleaseMode) {
    dio.httpClientAdapter = NativeAdapter();
    retryDio.httpClientAdapter = NativeAdapter();
  }

  dio.interceptors.addAll([
    AuthInterceptor(
      ref,
      retryDio: retryDio,
      onRefreshToken: ref.watch(tokenRefreshCallbackProvider),
      onAuthFailure: ref.watch(onAuthFailureCallbackProvider),
      onTokenRotated: () =>
          ref.read(accessTokenVersionProvider.notifier).bump(),
    ),
    if (EnvConfig.enableLogging) LoggingInterceptor(ref),
  ]);

  ref.onDispose(() {
    dio.close();
    retryDio.close();
  });

  return dio;
}
