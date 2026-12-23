import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/core/constants/storage_keys.dart';
import 'package:riverpod_go_router_boilerplate/core/storage/secure_storage.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/logger.dart';

/// Callback type for token refresh logic.
///
/// Returns `true` if refresh succeeded and new tokens were saved via
/// [saveTokens], `false` otherwise.
typedef TokenRefreshCallback = Future<bool> Function(
  String? refreshToken,
  Future<void> Function(String accessToken, String? refreshToken) saveTokens,
);

/// Callback type for handling unrecoverable authentication failures.
typedef OnAuthFailureCallback = FutureOr<void> Function();

/// Interceptor for attaching Bearer tokens and performing single-flight
/// token refresh on HTTP 401 responses.
///
/// Design invariants:
/// - Extends [Interceptor] (not `QueuedInterceptor`) so concurrent requests
///   share a single in-flight [Completer] without deadlocking Dio's queue.
/// - Retries execute through [retryDio] (a separate [Dio] instance without
///   [AuthInterceptor]) and set [retriedExtraKey] so a 401 never loops.
/// - Requests with `extra[skipAuthExtraKey] == true` bypass token attachment
///   and 401 refresh handling (e.g. login/refresh endpoints).
class AuthInterceptor extends Interceptor {
  /// Creates an [AuthInterceptor] instance.
  new(
    this._ref, {
    required this.retryDio,
    this.onRefreshToken,
    this.onAuthFailure,
    this.onTokenRotated,
  });

  /// Request `extra` key to skip auth header injection and 401 refresh.
  static const String skipAuthExtraKey = 'skipAuth';

  /// Request `extra` key marking a request that was already retried once.
  static const String retriedExtraKey = '__auth_retried__';

  final Ref _ref;

  /// Dedicated Dio instance (without [AuthInterceptor]) used to replay
  /// requests after a successful token refresh.
  final Dio retryDio;

  /// Optional callback implementing backend token refresh.
  final TokenRefreshCallback? onRefreshToken;

  /// Optional callback invoked when refresh fails and tokens are cleared.
  final OnAuthFailureCallback? onAuthFailure;

  /// Optional callback invoked once whenever a single-flight refresh persists
  /// a rotated access token.
  final VoidCallback? onTokenRotated;

  Completer<bool>? _refreshCompleter;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra[skipAuthExtraKey] == true) {
      handler.next(options);
      return;
    }

    final storage = _ref.read(secureStorageProvider);
    final token = await storage.read(key: StorageKeys.accessToken);

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;
    final isUnauthorized = err.response?.statusCode == 401;
    final skipAuth = options.extra[skipAuthExtraKey] == true;
    final alreadyRetried = options.extra[retriedExtraKey] == true;

    if (!isUnauthorized || skipAuth || alreadyRetried) {
      handler.next(err);
      return;
    }

    // Coalesce concurrent 401s onto a single in-flight refresh operation.
    final ongoingRefresh = _refreshCompleter;
    if (ongoingRefresh != null) {
      final refreshed = await ongoingRefresh.future;
      if (refreshed) {
        await _retryAndResolve(options, err, handler);
        return;
      }
      handler.next(err);
      return;
    }

    final completer = Completer<bool>();
    _refreshCompleter = completer;

    var refreshed = false;
    try {
      refreshed = await _refreshToken();
    } on Object catch (_) {
      refreshed = false;
    } finally {
      _refreshCompleter = null;
      if (!completer.isCompleted) {
        completer.complete(refreshed);
      }
    }

    if (refreshed) {
      await _retryAndResolve(options, err, handler);
      return;
    }

    await _handleAuthFailure();
    handler.next(err);
  }

  Future<void> _retryAndResolve(
    RequestOptions options,
    DioException originalError,
    ErrorInterceptorHandler handler,
  ) async {
    try {
      final storage = _ref.read(secureStorageProvider);
      final token = await storage.read(key: StorageKeys.accessToken);
      final retryOptions = options.copyWith(
        headers: {
          ...options.headers,
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
        extra: {...options.extra, retriedExtraKey: true},
      );
      final response = await retryDio.fetch<Object?>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    } on Object catch (_) {
      handler.next(originalError);
    }
  }

  Future<bool> _refreshToken() async {
    final refreshCallback = onRefreshToken;
    if (refreshCallback == null) {
      return false;
    }

    final storage = _ref.read(secureStorageProvider);
    final refreshToken = await storage.read(key: StorageKeys.refreshToken);
    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    return await refreshCallback(refreshToken, (
      accessToken,
      newRefreshToken,
    ) async {
      await storage.write(key: StorageKeys.accessToken, value: accessToken);
      if (newRefreshToken != null) {
        await storage.write(
          key: StorageKeys.refreshToken,
          value: newRefreshToken,
        );
      }
      onTokenRotated?.call();
    });
  }

  Future<void> _handleAuthFailure() async {
    final storage = _ref.read(secureStorageProvider);
    await storage.delete(key: StorageKeys.accessToken);
    await storage.delete(key: StorageKeys.refreshToken);
    await onAuthFailure?.call();
  }
}

/// Interceptor for logging sanitized HTTP requests and responses in debug mode.
///
/// Redacts sensitive headers and body fields (passwords, tokens, secrets) so
/// credentials never leak into device or CI logs.
class LoggingInterceptor extends Interceptor {
  /// Creates a [LoggingInterceptor] instance.
  new(this._ref);

  final Ref _ref;

  static const Set<String> _sensitiveKeys = {
    'authorization',
    'cookie',
    'set-cookie',
    'x-api-key',
    'api_key',
    'apikey',
    'password',
    'current_password',
    'new_password',
    'confirm_password',
    'token',
    'access_token',
    'refresh_token',
    'id_token',
    'secret',
    'client_secret',
    'otp',
    'pin',
    'cvv',
  };

  /// Placeholder used in place of redacted values.
  static const String redactedValue = '[REDACTED]';

  AppLogger get _logger => _ref.read(loggerProvider);

  /// Recursively redact sensitive keys from maps and lists.
  @visibleForTesting
  static Object? redact(Object? value) {
    if (value is Map) {
      return value.map((key, entryValue) {
        final keyStr = key.toString().toLowerCase();
        if (_sensitiveKeys.contains(keyStr)) {
          return MapEntry(key, redactedValue);
        }
        return MapEntry(key, redact(entryValue));
      });
    }
    if (value is List) {
      return value.map(redact).toList();
    }
    return value;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (kDebugMode) {
      _logger.d('→ ${options.method} ${options.uri}');
      if (options.data != null) {
        _logger.d('   Body: ${redact(options.data)}');
      }
    }
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (kDebugMode) {
      _logger.d('← ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      _logger.e(
        '✖ ${err.response?.statusCode ?? 'NETWORK'} ${err.requestOptions.uri}',
        error: err.message,
      );
    }
    handler.next(err);
  }
}
