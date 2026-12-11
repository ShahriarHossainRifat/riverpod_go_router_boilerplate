import 'package:meta/meta.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_flags.g.dart';

/// Runtime app-level flags (maintenance mode, force update, feature flags).
///
/// Decoupled from any vendor SDK. Feed this from your backend `/config`
/// endpoint or an optional Remote Config adapter.
@immutable
final class AppFlagsState {
  /// Creates an [AppFlagsState].
  const new({
    this.isMaintenanceMode = false,
    this.maintenanceMessage,
    this.requiresForceUpdate = false,
    this.minimumVersion,
    this.featureFlags = const {},
  });

  /// Whether the app is currently in maintenance mode.
  final bool isMaintenanceMode;

  /// Optional message displayed on the maintenance screen.
  final String? maintenanceMessage;

  /// Whether the client must update before continuing.
  final bool requiresForceUpdate;

  /// Minimum supported app version string.
  final String? minimumVersion;

  /// Arbitrary boolean feature flags.
  final Map<String, bool> featureFlags;

  /// Returns the flag value for [key], or [defaultValue] if unset.
  bool flag(String key, {bool defaultValue = false}) =>
      featureFlags[key] ?? defaultValue;

  /// Returns a copy with selected fields replaced.
  AppFlagsState copyWith({
    bool? isMaintenanceMode,
    String? maintenanceMessage,
    bool? requiresForceUpdate,
    String? minimumVersion,
    Map<String, bool>? featureFlags,
  }) {
    return AppFlagsState(
      isMaintenanceMode: isMaintenanceMode ?? this.isMaintenanceMode,
      maintenanceMessage: maintenanceMessage ?? this.maintenanceMessage,
      requiresForceUpdate: requiresForceUpdate ?? this.requiresForceUpdate,
      minimumVersion: minimumVersion ?? this.minimumVersion,
      featureFlags: featureFlags ?? this.featureFlags,
    );
  }
}

/// Manages runtime [AppFlagsState] via Riverpod code generation.
@Riverpod(keepAlive: true)
class AppFlags extends _$AppFlags {
  @override
  AppFlagsState build() => const AppFlagsState();

  /// Replace the entire flag snapshot (e.g. after fetching `/config`).
  void update(AppFlagsState next) => state = next;

  /// Toggle maintenance mode.
  void setMaintenance({required bool enabled, String? message}) {
    state = state.copyWith(
      isMaintenanceMode: enabled,
      maintenanceMessage: message,
    );
  }
}
