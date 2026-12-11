import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/app/app_config.dart';
import 'package:riverpod_go_router_boilerplate/app/presentation/pages/error_page.dart';
import 'package:riverpod_go_router_boilerplate/app/router/routes.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/app_lifecycle_notifier.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/app_lifecycle_state.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_state_machine.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';

part 'app_router.g.dart';

/// Provider for the app [GoRouter].
///
/// Built once and kept alive. Reactive redirects are driven via
/// `GoRouter.refreshListenable` fed by `ref.listen` — never `ref.watch` —
/// so auth or lifecycle changes never destroy and recreate the router.
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final refreshNotifier = ValueNotifier<int>(0);
  void triggerRefresh() => refreshNotifier.value++;

  ref
    ..listen(appLifecycleNotifierProvider, (_, _) => triggerRefresh())
    ..listen(sessionStateProvider, (_, _) => triggerRefresh())
    ..onDispose(refreshNotifier.dispose);

  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: RoutePaths.splash,
    debugLogDiagnostics: kDebugMode,
    refreshListenable: refreshNotifier,
    routes: $appRoutes,
    redirect: (context, state) => _handleRedirect(ref, state.uri.path),
    errorBuilder: (context, state) => ErrorPage(path: state.uri.path),
  );

  ref.onDispose(router.dispose);
  return router;
}

// ============================================================================
// Redirect Guards (Pure Functions — Unit-Testable Without Flutter)
// ============================================================================

String? _handleRedirect(Ref ref, String path) {
  final lifecycleState = ref.read(appLifecycleNotifierProvider);
  final sessionState = ref.read(sessionStateProvider);
  final startupState = ref.read(currentStartupStateProvider);

  return evaluateRouteRedirect(
    path: path,
    lifecycleState: lifecycleState,
    sessionState: sessionState,
    startupState: startupState,
    authEnabled: AppConfig.authEnabled,
  );
}

/// Pure redirect evaluator for unit-testing route guards without Flutter UI.
@visibleForTesting
String? evaluateRouteRedirect({
  required String path,
  required AppLifecycleState lifecycleState,
  required SessionState sessionState,
  required StartupState startupState,
  required bool authEnabled,
}) {
  return _guardLoading(path, sessionState) ??
      _guardInitialization(path, lifecycleState) ??
      _guardMaintenance(path, startupState) ??
      _guardForceUpdate(path, startupState) ??
      _guardAuth(path, sessionState, authEnabled: authEnabled);
}

String? _guardLoading(String path, SessionState sessionState) {
  if (sessionState.isLoading && path != RoutePaths.splash) {
    return RoutePaths.splash;
  }
  return null;
}

String? _guardInitialization(String path, AppLifecycleState lifecycleState) {
  if (!lifecycleState.isInitialized && path != RoutePaths.splash) {
    return RoutePaths.splash;
  }
  return null;
}

String? _guardMaintenance(String path, StartupState startupState) {
  if (startupState is MaintenanceState) {
    return path == RoutePaths.maintenance ? null : RoutePaths.maintenance;
  }
  if (path == RoutePaths.maintenance) {
    return RoutePaths.home;
  }
  return null;
}

String? _guardForceUpdate(String path, StartupState startupState) {
  if (startupState is ForceUpdateState) {
    return path == RoutePaths.forceUpdate ? null : RoutePaths.forceUpdate;
  }
  if (path == RoutePaths.forceUpdate) {
    return RoutePaths.home;
  }
  return null;
}

String? _guardAuth(
  String path,
  SessionState sessionState, {
  required bool authEnabled,
}) {
  if (!authEnabled || path == RoutePaths.splash) {
    return null;
  }

  final isLoggedIn = sessionState.isAuthenticated;
  final isPublic = RoutePaths.publicPaths.contains(path);

  if (!isPublic && !isLoggedIn) {
    return RoutePaths.login;
  }

  if (isLoggedIn && path == RoutePaths.login) {
    return RoutePaths.home;
  }

  return null;
}
