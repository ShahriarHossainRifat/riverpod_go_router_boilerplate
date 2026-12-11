import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/logger.dart';

part 'app_observability.g.dart';

/// Minimal analytics & crash-reporting seam.
///
/// Default implementation logs locally via [AppLogger]. Override
/// [analyticsSinkProvider] or [crashReporterProvider] in `ProviderScope`
/// when integrating Firebase, Sentry, PostHog, or Datadog.
abstract interface class AnalyticsSink {
  /// Record a screen view event.
  void logScreenView(String screenName);

  /// Record a named domain event with optional parameters.
  void logEvent(String name, [Map<String, Object?> parameters = const {}]);
}

/// Minimal crash-reporting seam.
abstract interface class CrashReporter {
  /// Record an uncaught or fatal error.
  void recordError(Object error, StackTrace? stackTrace, {String? reason});
}

/// Default logger-backed [AnalyticsSink].
final class LoggerAnalyticsSink implements AnalyticsSink {
  /// Creates a [LoggerAnalyticsSink].
  const new();

  @override
  void logScreenView(String screenName) {
    AppLogger.instance.d('Screen view: $screenName');
  }

  @override
  void logEvent(String name, [Map<String, Object?> parameters = const {}]) {
    AppLogger.instance.d(
      'Event: $name${parameters.isEmpty ? '' : ' $parameters'}',
    );
  }
}

/// Default logger-backed [CrashReporter].
final class LoggerCrashReporter implements CrashReporter {
  /// Creates a [LoggerCrashReporter].
  const new();

  @override
  void recordError(Object error, StackTrace? stackTrace, {String? reason}) {
    AppLogger.instance.e(
      reason ?? 'Uncaught error',
      error: error,
      stackTrace: stackTrace,
    );
  }
}

/// Provider for [AnalyticsSink]. Override in `ProviderScope` for production SDKs.
@Riverpod(keepAlive: true)
AnalyticsSink analyticsSink(Ref ref) => const LoggerAnalyticsSink();

/// Provider for [CrashReporter]. Override in `ProviderScope` for production SDKs.
@Riverpod(keepAlive: true)
CrashReporter crashReporter(Ref ref) => const LoggerCrashReporter();
