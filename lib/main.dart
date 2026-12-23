import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/app/bootstrap.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';

/// Application entry point.
///
/// Uses [runGuardedApp] to wrap the app in a guarded zone for comprehensive
/// error catching in production. Passes `useMocks: false` so app builds target
/// the configured API by default (override locally with
/// `--dart-define=USE_MOCKS=true`), while uninitialized tests stay on mocks.
void main() {
  runGuardedApp(
    useMocks: false,
    appBuilder: (sharedPreferences, connectivity) => ProviderScope(
      retry: appProviderRetry,
      observers: const [AppProviderObserver()],
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        connectivityServiceProvider.overrideWithValue(connectivity),
      ],
      child: const AppBootstrap(),
    ),
  );
}
