import 'package:riverpod_go_router_boilerplate/app/router/routes.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_state_machine.dart';

/// Maps startup states to their corresponding typed route locations.
class StartupRouteMapper {
  const new _();

  /// Get the route path for a given [StartupState].
  static String map(StartupState state) {
    return switch (state) {
      MaintenanceState() => RoutePaths.maintenance,
      ForceUpdateState() => RoutePaths.forceUpdate,
      OnboardingState() => RoutePaths.onboarding,
      UnauthenticatedState() => RoutePaths.login,
      AuthenticatedState() => RoutePaths.home,
      PublicState() => RoutePaths.home,
    };
  }
}
