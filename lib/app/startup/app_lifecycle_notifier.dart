import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/app/app_config.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/app_lifecycle_state.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_events.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_signals.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_state_machine.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/startup_state_resolver.dart';
import 'package:riverpod_go_router_boilerplate/core/config/app_flags.dart';
import 'package:riverpod_go_router_boilerplate/core/session/session.dart';
import 'package:riverpod_go_router_boilerplate/features/onboarding/data/onboarding_service.dart';

part 'app_lifecycle_notifier.g.dart';

/// Notifier that manages app startup lifecycle and state transitions.
@Riverpod(keepAlive: true)
class AppLifecycleNotifier extends _$AppLifecycleNotifier {
  @override
  AppLifecycleState build() => const AppLifecycleState.initial();

  /// Initialize the app lifecycle by processing the launch event.
  Future<void> initialize() async {
    if (state.isInitialized) return;

    await processEvent(const AppLaunched());
    state = state.copyWith(isInitialized: true);
  }

  /// Process a startup event and potentially transition to a new state.
  Future<void> processEvent(StartupEvent event) async {
    final signals = _collectSignals(event);
    final newState = StartupStateResolver.resolve(signals);

    if (!_isSameStateType(newState, state.currentState)) {
      _transitionTo(newState, event);
    } else {
      state = state.copyWith(lastEvent: event);
    }
  }

  /// Manually trigger re-evaluation of the current state.
  Future<void> reevaluate() async {
    final signals = _collectCurrentSignals();
    final newState = StartupStateResolver.resolve(signals);

    if (!_isSameStateType(newState, state.currentState)) {
      _transitionTo(newState, null);
    }
  }

  StartupSignals _collectSignals(StartupEvent event) {
    final flags = ref.read(appFlagsProvider);
    return switch (event) {
      AppLaunched() => _collectCurrentSignals(),
      UserAuthenticated() => StartupSignals(
        isInMaintenance: flags.isMaintenanceMode,
        maintenanceMessage: flags.maintenanceMessage,
        requiresForceUpdate: flags.requiresForceUpdate,
        minimumVersion: flags.minimumVersion,
        hasCompletedOnboarding: _checkOnboarding(),
        isAuthenticated: true,
        isAuthEnabled: AppConfig.authEnabled,
        isOnboardingEnabled: AppConfig.onboardingEnabled,
      ),
      UserLoggedOut() || SessionExpiredEvent() => StartupSignals(
        isInMaintenance: flags.isMaintenanceMode,
        maintenanceMessage: flags.maintenanceMessage,
        requiresForceUpdate: flags.requiresForceUpdate,
        minimumVersion: flags.minimumVersion,
        hasCompletedOnboarding: _checkOnboarding(),
        isAuthenticated: false,
        isAuthEnabled: AppConfig.authEnabled,
        isOnboardingEnabled: AppConfig.onboardingEnabled,
      ),
      OnboardingCompleted() => StartupSignals(
        isInMaintenance: flags.isMaintenanceMode,
        maintenanceMessage: flags.maintenanceMessage,
        requiresForceUpdate: flags.requiresForceUpdate,
        minimumVersion: flags.minimumVersion,
        hasCompletedOnboarding: true,
        isAuthenticated: _checkAuth(),
        isAuthEnabled: AppConfig.authEnabled,
        isOnboardingEnabled: AppConfig.onboardingEnabled,
      ),
      MaintenanceEnabled(:final message) => StartupSignals(
        isInMaintenance: true,
        maintenanceMessage: message ?? flags.maintenanceMessage,
        requiresForceUpdate: flags.requiresForceUpdate,
        minimumVersion: flags.minimumVersion,
        hasCompletedOnboarding: _checkOnboarding(),
        isAuthenticated: _checkAuth(),
        isAuthEnabled: AppConfig.authEnabled,
        isOnboardingEnabled: AppConfig.onboardingEnabled,
      ),
      MaintenanceDisabled() => StartupSignals(
        isInMaintenance: false,
        requiresForceUpdate: flags.requiresForceUpdate,
        minimumVersion: flags.minimumVersion,
        hasCompletedOnboarding: _checkOnboarding(),
        isAuthenticated: _checkAuth(),
        isAuthEnabled: AppConfig.authEnabled,
        isOnboardingEnabled: AppConfig.onboardingEnabled,
      ),
      _ => _collectCurrentSignals(),
    };
  }

  StartupSignals _collectCurrentSignals() {
    final flags = ref.read(appFlagsProvider);
    return StartupSignals(
      isInMaintenance: flags.isMaintenanceMode,
      maintenanceMessage: flags.maintenanceMessage,
      requiresForceUpdate: flags.requiresForceUpdate,
      minimumVersion: flags.minimumVersion,
      hasCompletedOnboarding: _checkOnboarding(),
      isAuthenticated: _checkAuth(),
      isAuthEnabled: AppConfig.authEnabled,
      isOnboardingEnabled: AppConfig.onboardingEnabled,
    );
  }

  bool _checkOnboarding() {
    try {
      return ref.read(onboardingServiceProvider).isCompleted;
    } on Object catch (_) {
      return true;
    }
  }

  bool _checkAuth() => ref.read(sessionStateProvider).isAuthenticated;

  void _transitionTo(StartupState newState, StartupEvent? event) {
    state = AppLifecycleState(
      currentState: newState,
      lastEvent: event,
      previousState: state.currentState,
      isInitialized: state.isInitialized,
    );
  }

  bool _isSameStateType(StartupState a, StartupState b) {
    return switch ((a, b)) {
      (AuthenticatedState(), AuthenticatedState()) => true,
      (UnauthenticatedState(), UnauthenticatedState()) => true,
      (OnboardingState(), OnboardingState()) => true,
      (MaintenanceState(), MaintenanceState()) => true,
      (ForceUpdateState(), ForceUpdateState()) => true,
      (PublicState(), PublicState()) => true,
      _ => false,
    };
  }

  /// Called when a user successfully logs in.
  Future<void> onUserLoggedIn(String userId) =>
      processEvent(UserAuthenticated(userId: userId));

  /// Called when a user logs out.
  Future<void> onUserLoggedOut() => processEvent(const UserLoggedOut());

  /// Called when a user session expires.
  Future<void> onSessionExpired({String? reason}) =>
      processEvent(SessionExpiredEvent(reason: reason));

  /// Called when onboarding is completed.
  Future<void> onOnboardingCompleted() =>
      processEvent(const OnboardingCompleted());

  /// Called when maintenance mode is enabled or disabled.
  Future<void> onMaintenanceModeChanged({required bool isEnabled}) =>
      processEvent(
        isEnabled ? const MaintenanceEnabled() : const MaintenanceDisabled(),
      );
}

/// Backward-compatible alias for [appLifecycleProvider].
AppLifecycleNotifierProvider get appLifecycleNotifierProvider =>
    appLifecycleProvider;

/// Current startup state.
@riverpod
StartupState currentStartupState(Ref ref) {
  return ref.watch(appLifecycleProvider).currentState;
}

/// Whether app lifecycle initialization has completed.
@riverpod
bool isLifecycleInitialized(Ref ref) {
  return ref.watch(appLifecycleProvider).isInitialized;
}
