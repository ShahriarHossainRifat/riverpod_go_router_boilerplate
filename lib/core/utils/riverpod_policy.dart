import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/core/result/result.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/logger.dart';

/// Maximum number of automatic retries for transient provider failures.
const int maxProviderRetries = 2;

/// Bounded Riverpod 3 retry policy for [ProviderScope.retry].
///
/// Prevents infinite background retries on permanent errors (auth, validation,
/// client 4xx, programming [Error]s) while allowing up to [maxProviderRetries]
/// retries with short backoff for transient failures.
Duration? appProviderRetry(int retryCount, Object error) {
  if (retryCount >= maxProviderRetries) {
    return null;
  }

  // Never retry programming errors or non-transient domain errors.
  if (error is Error ||
      error is AuthException ||
      error is ValidationException) {
    return null;
  }

  if (error is NetworkException) {
    final statusCode = error.statusCode;
    if (statusCode != null && statusCode >= 400 && statusCode < 500) {
      return null;
    }
  }

  // Exponential backoff: 500ms -> 1500ms.
  return Duration(milliseconds: 500 * (retryCount * 2 + 1));
}

/// Global [ProviderObserver] that forwards provider failures to [AppLogger].
final class AppProviderObserver extends ProviderObserver {
  /// Creates an [AppProviderObserver].
  const new();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    AppLogger.instance.e(
      'Provider failed: ${context.provider.name ?? context.provider.runtimeType}',
      error: error,
      stackTrace: stackTrace,
    );
  }
}
