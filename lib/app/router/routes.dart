import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/presentation/force_update_page.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/presentation/maintenance_page.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/presentation/splash_page.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/presentation/pages/login_page.dart';
import 'package:riverpod_go_router_boilerplate/features/home/presentation/pages/home_page.dart';
import 'package:riverpod_go_router_boilerplate/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:riverpod_go_router_boilerplate/features/settings/presentation/pages/settings_page.dart';
import 'package:riverpod_go_router_boilerplate/l10n/generated/app_localizations.dart';

part 'routes.g.dart';

/// Canonical path constants shared by typed routes and pure redirect guards.
abstract final class RoutePaths {
  /// Splash route path.
  static const String splash = '/splash';

  /// Login route path.
  static const String login = '/login';

  /// Onboarding route path.
  static const String onboarding = '/onboarding';

  /// Maintenance route path.
  static const String maintenance = '/maintenance';

  /// Force-update route path.
  static const String forceUpdate = '/force-update';

  /// Home tab route path.
  static const String home = '/';

  /// Settings tab route path.
  static const String settings = '/settings';

  /// Paths accessible without authentication.
  static const Set<String> publicPaths = {
    splash,
    login,
    onboarding,
    maintenance,
    forceUpdate,
  };
}

/// Splash route shown during startup initialization.
@TypedGoRoute<SplashRoute>(path: RoutePaths.splash)
class SplashRoute extends GoRouteData with $SplashRoute {
  /// Creates a [SplashRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => const SplashPage();
}

/// Login route for unauthenticated users.
@TypedGoRoute<LoginRoute>(path: RoutePaths.login)
class LoginRoute extends GoRouteData with $LoginRoute {
  /// Creates a [LoginRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => const LoginPage();
}

/// First-run onboarding route.
@TypedGoRoute<OnboardingRoute>(path: RoutePaths.onboarding)
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  /// Creates an [OnboardingRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const OnboardingPage();
}

/// Maintenance-mode blocking route.
@TypedGoRoute<MaintenanceRoute>(path: RoutePaths.maintenance)
class MaintenanceRoute extends GoRouteData with $MaintenanceRoute {
  /// Creates a [MaintenanceRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const MaintenancePage();
}

/// Force-update blocking route.
@TypedGoRoute<ForceUpdateRoute>(path: RoutePaths.forceUpdate)
class ForceUpdateRoute extends GoRouteData with $ForceUpdateRoute {
  /// Creates a [ForceUpdateRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ForceUpdatePage();
}

/// Main authenticated shell with stateful indexed-stack tabs.
@TypedStatefulShellRoute<MainShellRouteData>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<HomeBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<HomeRoute>(path: RoutePaths.home),
      ],
    ),
    TypedStatefulShellBranch<SettingsBranchData>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<SettingsRoute>(path: RoutePaths.settings),
      ],
    ),
  ],
)
class MainShellRouteData extends StatefulShellRouteData {
  /// Creates a [MainShellRouteData].
  const new();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) {
    return MainShellScaffold(navigationShell: navigationShell);
  }
}

/// Home tab branch.
class HomeBranchData extends StatefulShellBranchData {
  /// Creates a [HomeBranchData].
  const new();
}

/// Settings tab branch.
class SettingsBranchData extends StatefulShellBranchData {
  /// Creates a [SettingsBranchData].
  const new();
}

/// Home screen route.
class HomeRoute extends GoRouteData with $HomeRoute {
  /// Creates a [HomeRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) => const HomePage();
}

/// Settings screen route.
class SettingsRoute extends GoRouteData with $SettingsRoute {
  /// Creates a [SettingsRoute].
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsPage();
}

/// Adaptive shell scaffold: bottom [NavigationBar] on compact widths,
/// [NavigationRail] on medium/expanded screens.
///
/// Wraps both layouts in [PopScope] so system back:
/// - pops any nested/pushed route first,
/// - returns from non-Home tab roots back to branch `0` (Home), and
/// - exits normally when already at the Home root.
class MainShellScaffold extends StatelessWidget {
  /// Creates a [MainShellScaffold].
  const new({required this.navigationShell, super.key});

  /// The stateful branch navigation shell managed by GoRouter.
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isWide = MediaQuery.sizeOf(context).width >= 600;

    void onSelect(int index) {
      navigationShell.goBranch(
        index,
        initialLocation: index == navigationShell.currentIndex,
      );
    }

    final router = GoRouter.of(context);
    final canPop = navigationShell.currentIndex == 0 || router.canPop();

    final Widget scaffold = isWide
        ? Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: navigationShell.currentIndex,
                  onDestinationSelected: onSelect,
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home),
                      label: Text(l10n.home),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings),
                      label: Text(l10n.settings),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1, thickness: 1),
                Expanded(child: navigationShell),
              ],
            ),
          )
        : Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: onSelect,
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: l10n.home,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: l10n.settings,
                ),
              ],
            ),
          );

    return PopScope(
      canPop: canPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (router.canPop()) {
          router.pop();
          return;
        }
        if (navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: scaffold,
    );
  }
}
