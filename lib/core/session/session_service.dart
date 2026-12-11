import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/session/session_state.dart';

part 'session_service.g.dart';

/// Callback type for invalidating user-specific providers on logout.
typedef InvalidateProvidersCallback = void Function(Ref ref);

/// Callback type for feature-layer logout execution (registered by auth).
typedef LogoutExecutor = Future<void> Function();

/// Feature-agnostic session state holder.
///
/// Auth implementations push state transitions into [Session] via
/// `ref.read(sessionProvider.notifier).setState(...)`, keeping `core/session`
/// completely decoupled from `features/auth`.
@Riverpod(keepAlive: true)
class Session extends _$Session {
  @override
  SessionState build() => const SessionInactive();

  /// Update the current session state.
  void setState(SessionState next) => state = next;
}

/// Reactive read-only view of the current [SessionState].
@riverpod
SessionState sessionState(Ref ref) => ref.watch(sessionProvider);

/// Convenience boolean indicating whether the user is authenticated.
@riverpod
bool isAuthenticated(Ref ref) =>
    ref.watch(sessionStateProvider).isAuthenticated;

/// Service for imperative session operations (logout, cleanup callbacks).
class SessionService {
  /// Creates a [SessionService].
  new(this._ref);

  final Ref _ref;
  final List<InvalidateProvidersCallback> _logoutCallbacks = [];
  LogoutExecutor? _logoutExecutor;

  /// Register the feature-layer logout executor (e.g. `AuthNotifier.logout`).
  void registerLogoutExecutor(LogoutExecutor executor) {
    _logoutExecutor = executor;
  }

  /// Register a callback to invalidate user-specific providers on logout.
  void addLogoutCallback(InvalidateProvidersCallback callback) {
    _logoutCallbacks.add(callback);
  }

  /// Remove a previously registered logout callback.
  void removeLogoutCallback(InvalidateProvidersCallback callback) {
    _logoutCallbacks.remove(callback);
  }

  /// Current session state (non-reactive).
  SessionState get currentState => _ref.read(sessionStateProvider);

  /// Whether the current session is active and not expiring soon.
  Future<bool> validateSession() async {
    final state = currentState;
    if (state is SessionActive) {
      return !state.isExpiringSoon;
    }
    return false;
  }

  /// End the current session, running all registered cleanup callbacks first.
  Future<void> endSession() async {
    for (final callback in List<InvalidateProvidersCallback>.of(
      _logoutCallbacks,
    )) {
      callback(_ref);
    }

    final executor = _logoutExecutor;
    if (executor != null) {
      await executor();
    } else {
      _ref.read(sessionProvider.notifier).setState(const SessionInactive());
    }
  }
}

/// Provider for [SessionService].
@Riverpod(keepAlive: true)
SessionService sessionService(Ref ref) => SessionService(ref);
