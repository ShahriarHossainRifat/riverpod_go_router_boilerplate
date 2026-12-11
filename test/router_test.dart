import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/app/router/app_router.dart';
import 'package:riverpod_go_router_boilerplate/app/router/routes.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/app_lifecycle_state.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_state_machine.dart';
import 'package:riverpod_go_router_boilerplate/core/session/session_state.dart';

void main() {
  group('RoutePaths', () {
    test('defines canonical public and protected route paths', () {
      expect(RoutePaths.splash, '/splash');
      expect(RoutePaths.login, '/login');
      expect(RoutePaths.home, '/');
      expect(RoutePaths.settings, '/settings');
      expect(RoutePaths.maintenance, '/maintenance');
      expect(RoutePaths.forceUpdate, '/force-update');

      expect(RoutePaths.publicPaths.contains(RoutePaths.splash), isTrue);
      expect(RoutePaths.publicPaths.contains(RoutePaths.login), isTrue);
      expect(RoutePaths.publicPaths.contains(RoutePaths.home), isFalse);
      expect(RoutePaths.publicPaths.contains(RoutePaths.settings), isFalse);
    });
  });

  group('evaluateRouteRedirect', () {
    const initialized = AppLifecycleState(
      currentState: AuthenticatedState(),
      lastEvent: null,
      isInitialized: true,
    );
    const uninitialized = AppLifecycleState.initial();
    const activeSession = SessionActive(userId: 'user_1');
    const inactiveSession = SessionInactive();
    const loadingSession = SessionLoading();

    test('holds on splash while session is loading', () {
      expect(
        evaluateRouteRedirect(
          path: RoutePaths.home,
          lifecycleState: initialized,
          sessionState: loadingSession,
          startupState: const AuthenticatedState(),
          authEnabled: true,
        ),
        RoutePaths.splash,
      );
    });

    test('forces splash while lifecycle is uninitialized', () {
      expect(
        evaluateRouteRedirect(
          path: RoutePaths.settings,
          lifecycleState: uninitialized,
          sessionState: activeSession,
          startupState: const AuthenticatedState(),
          authEnabled: true,
        ),
        RoutePaths.splash,
      );
    });

    test(
      'redirects all routes to maintenance when MaintenanceState is active',
      () {
        expect(
          evaluateRouteRedirect(
            path: RoutePaths.home,
            lifecycleState: initialized,
            sessionState: activeSession,
            startupState: const MaintenanceState(),
            authEnabled: true,
          ),
          RoutePaths.maintenance,
        );
        expect(
          evaluateRouteRedirect(
            path: RoutePaths.maintenance,
            lifecycleState: initialized,
            sessionState: activeSession,
            startupState: const MaintenanceState(),
            authEnabled: true,
          ),
          isNull,
        );
      },
    );

    test('redirects to force-update when ForceUpdateState is active', () {
      expect(
        evaluateRouteRedirect(
          path: RoutePaths.home,
          lifecycleState: initialized,
          sessionState: activeSession,
          startupState: const ForceUpdateState(),
          authEnabled: true,
        ),
        RoutePaths.forceUpdate,
      );
    });

    test('redirects unauthenticated users from protected routes to login', () {
      expect(
        evaluateRouteRedirect(
          path: RoutePaths.settings,
          lifecycleState: initialized,
          sessionState: inactiveSession,
          startupState: const UnauthenticatedState(),
          authEnabled: true,
        ),
        RoutePaths.login,
      );
    });

    test('redirects authenticated users away from login to home', () {
      expect(
        evaluateRouteRedirect(
          path: RoutePaths.login,
          lifecycleState: initialized,
          sessionState: activeSession,
          startupState: const AuthenticatedState(),
          authEnabled: true,
        ),
        RoutePaths.home,
      );
    });

    test('allows protected routes when auth is disabled', () {
      expect(
        evaluateRouteRedirect(
          path: RoutePaths.settings,
          lifecycleState: initialized,
          sessionState: inactiveSession,
          startupState: const PublicState(),
          authEnabled: false,
        ),
        isNull,
      );
    });
  });
}
