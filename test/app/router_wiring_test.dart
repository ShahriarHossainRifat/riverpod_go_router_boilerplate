import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_go_router_boilerplate/app/router/app_router.dart';
import 'package:riverpod_go_router_boilerplate/app/router/routes.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/app_lifecycle_notifier.dart';
import 'package:riverpod_go_router_boilerplate/config/env_config.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/domain/entities/user.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/domain/repositories/auth_repository.dart';
import 'package:riverpod_go_router_boilerplate/l10n/generated/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuthRepo implements AuthRepository {
  const new();

  @override
  Future<bool> isAuthenticated() async => true;

  @override
  Future<Result<User>> login(String email, String password) async =>
      const Success(User(id: 'u1', email: 'ada@example.com', name: 'Ada'));

  @override
  Future<Result<void>> logout() async => const Success(null);

  @override
  Future<Result<User>> restoreSession() async =>
      const Success(User(id: 'u1', email: 'ada@example.com', name: 'Ada'));
}

void main() {
  setUpAll(() {
    EnvConfig.initialize(environment: Environment.dev);
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
  });

  group('appRouterProvider wiring', () {
    test('keeps the exact same GoRouter instance across session changes', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final routerBefore = container.read(appRouterProvider);

      container
          .read(sessionProvider.notifier)
          .setState(const SessionActive(userId: 'user_1'));
      final routerAfterLogin = container.read(appRouterProvider);

      container
          .read(sessionProvider.notifier)
          .setState(const SessionInactive());
      final routerAfterLogout = container.read(appRouterProvider);

      expect(identical(routerBefore, routerAfterLogin), isTrue);
      expect(identical(routerBefore, routerAfterLogout), isTrue);
    });
  });

  group('MainShellScaffold adaptive navigation', () {
    Future<void> pumpShellAtSize(
      WidgetTester tester,
      Size size,
      SharedPreferences prefs,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(const _FakeAuthRepo()),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(sessionProvider.notifier)
          .setState(const SessionActive(userId: 'u1'));
      await container.read(appLifecycleNotifierProvider.notifier).initialize();

      final router = container.read(appRouterProvider);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            theme: AppTheme.light,
            supportedLocales: supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      );

      router.go(RoutePaths.home);
      await tester.pump(AppConstants.splashDuration);
      await tester.pumpAndSettle();
    }

    testWidgets('uses NavigationBar on compact width (<600dp)', (tester) async {
      final prefs = await SharedPreferences.getInstance();
      await pumpShellAtSize(tester, const Size(390, 844), prefs);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('uses NavigationRail on expanded width (>=600dp)', (
      tester,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      await pumpShellAtSize(tester, const Size(900, 800), prefs);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });
  });

  group('MainShellScaffold system back navigation', () {
    for (final layout in <({String name, Size size, bool isRail})>[
      (name: 'compact 390x844', size: const Size(390, 844), isRail: false),
      (name: 'wide 900x800', size: const Size(900, 800), isRail: true),
    ]) {
      testWidgets(
        'back returns tab root to Home, pops nested branch route first, '
        'pops root-pushed route, and allows exit on Home (${layout.name})',
        (tester) async {
          tester.view.physicalSize = layout.size;
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          final router = GoRouter(
            initialLocation: '/',
            routes: [
              StatefulShellRoute.indexedStack(
                builder: (context, state, shell) =>
                    MainShellScaffold(navigationShell: shell),
                branches: [
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: '/',
                        builder: (context, state) => const Text('HOME_ROOT'),
                      ),
                    ],
                  ),
                  StatefulShellBranch(
                    routes: [
                      GoRoute(
                        path: '/settings',
                        builder: (context, state) =>
                            const Text('SETTINGS_ROOT'),
                        routes: [
                          GoRoute(
                            path: 'details',
                            builder: (context, state) =>
                                const Text('SETTINGS_DETAILS'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: '/modal',
                builder: (context, state) => const Text('ROOT_MODAL'),
              ),
            ],
          );
          addTearDown(router.dispose);

          await tester.pumpWidget(
            MaterialApp.router(
              routerConfig: router,
              theme: AppTheme.light,
              supportedLocales: supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          );
          await tester.pumpAndSettle();

          final navFinder = layout.isRail
              ? find.byType(NavigationRail)
              : find.byType(NavigationBar);

          int selectedIndex() {
            if (layout.isRail) {
              return tester
                  .widget<NavigationRail>(find.byType(NavigationRail))
                  .selectedIndex!;
            }
            return tester
                .widget<NavigationBar>(find.byType(NavigationBar))
                .selectedIndex;
          }

          Future<void> tapTab(String label) async {
            await tester.tap(
              find.descendant(of: navFinder, matching: find.text(label)),
            );
            await tester.pumpAndSettle();
          }

          // Home root allows normal system pop / exit.
          expect(find.text('HOME_ROOT'), findsOneWidget);
          expect(selectedIndex(), 0);
          final homePopScope = tester.widget<PopScope<Object?>>(
            find
                .descendant(
                  of: find.byType(MainShellScaffold),
                  matching: find.byWidgetPredicate((w) => w is PopScope),
                )
                .first,
          );
          expect(homePopScope.canPop, isTrue);

          // Settings root -> back returns to Home.
          await tapTab('Settings');
          expect(selectedIndex(), 1);
          expect(find.text('SETTINGS_ROOT'), findsOneWidget);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(selectedIndex(), 0);
          expect(find.text('HOME_ROOT'), findsOneWidget);

          // Nested route /settings/details -> back pops to Settings root first,
          // then second back returns to Home.
          await tapTab('Settings');
          unawaited(router.push('/settings/details'));
          await tester.pumpAndSettle();
          expect(find.text('SETTINGS_DETAILS'), findsOneWidget);
          expect(selectedIndex(), 1);

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text('SETTINGS_DETAILS'), findsNothing);
          expect(find.text('SETTINGS_ROOT'), findsOneWidget);
          expect(selectedIndex(), 1);

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(selectedIndex(), 0);
          expect(find.text('HOME_ROOT'), findsOneWidget);

          // Root-level route pushed above shell pops cleanly back to shell tab.
          await tapTab('Settings');
          unawaited(router.push('/modal'));
          await tester.pumpAndSettle();
          expect(find.text('ROOT_MODAL'), findsOneWidget);

          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
          expect(find.text('ROOT_MODAL'), findsNothing);
          expect(find.text('SETTINGS_ROOT'), findsOneWidget);
          expect(selectedIndex(), 1);
        },
      );
    }
  });
}
