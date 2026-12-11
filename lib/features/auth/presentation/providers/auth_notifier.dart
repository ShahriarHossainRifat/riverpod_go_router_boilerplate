import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/data/repositories/auth_repository_provider.dart';
import 'package:riverpod_go_router_boilerplate/features/auth/domain/entities/user.dart';

part 'auth_notifier.g.dart';

/// Manages authentication state across the app lifecycle and pushes
/// transitions into the decoupled [sessionProvider].
@Riverpod(keepAlive: true)
class AuthNotifier extends _$AuthNotifier {
  @override
  Future<User?> build() async {
    ref.read(sessionServiceProvider).registerLogoutExecutor(logout);

    final repo = ref.watch(authRepositoryProvider);
    final result = await repo.restoreSession();
    final user = result.dataOrNull;

    // Update decoupled session state after the async boundary (never
    // synchronously during build()).
    ref
        .read(sessionProvider.notifier)
        .setState(
          user != null
              ? SessionActive(userId: user.id)
              : const SessionInactive(),
        );

    return user;
  }

  /// Attempt to login with credentials.
  Future<void> login(String email, String password) async {
    state = const AsyncLoading();

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.login(email, password);

    state = result.fold(
      onSuccess: (user) {
        ref
            .read(sessionProvider.notifier)
            .setState(SessionActive(userId: user.id));
        ref.read(analyticsSinkProvider).logEvent('login');
        return AsyncData(user);
      },
      onFailure: (error) {
        ref
            .read(sessionProvider.notifier)
            .setState(
              error is AuthException
                  ? SessionExpired(reason: error.message)
                  : const SessionInactive(),
            );
        return AsyncError(error, StackTrace.current);
      },
    );
  }

  /// Logout the current user.
  Future<void> logout() async {
    final repo = ref.read(authRepositoryProvider);
    final result = await repo.logout();

    result.fold(
      onSuccess: (_) {},
      onFailure: (error) {
        AppLogger.instance.w('Logout error: ${error.message}');
      },
    );

    state = const AsyncData(null);
    ref.read(sessionProvider.notifier).setState(const SessionInactive());
    ref.read(analyticsSinkProvider).logEvent('logout');
  }

  /// Check if user is currently authenticated.
  bool get isAuthenticated => state.value != null;

  /// Get the current user, or null if not authenticated.
  User? get currentUser => state.value;
}

/// Convenience provider for checking authentication status from auth state.
@riverpod
bool authIsAuthenticated(Ref ref) {
  final authState = ref.watch(authProvider);
  return authState.value != null;
}

/// Convenience provider for getting the current authenticated user.
@riverpod
User? currentAuthUser(Ref ref) {
  return ref.watch(authProvider).value;
}
