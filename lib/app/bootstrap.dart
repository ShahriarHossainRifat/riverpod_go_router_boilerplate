import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_go_router_boilerplate/app/app.dart';
import 'package:riverpod_go_router_boilerplate/config/env_config.dart';
import 'package:riverpod_go_router_boilerplate/core/observability/app_observability.dart';
import 'package:riverpod_go_router_boilerplate/core/storage/fresh_install_handler.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/connectivity.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Bootstrap the application: bindings, environment, and global error capture.
class AppBootstrap extends StatelessWidget {
  /// Creates the [AppBootstrap] widget.
  const new({super.key});

  static CrashReporter _crashReporter = const LoggerCrashReporter();

  /// Initialize the app before [runApp].
  static Future<void> initialize({
    Environment environment = Environment.dev,
    bool? useMocks,
    CrashReporter? crashReporter,
  }) async {
    WidgetsFlutterBinding.ensureInitialized();

    if (crashReporter != null) {
      _crashReporter = crashReporter;
    }

    EnvConfig.initialize(environment: environment, useMocks: useMocks);
    AppLogger.instance.i('Environment initialized: ${environment.name}');

    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );

    _setupErrorHandling();
    AppLogger.instance.i('App bootstrap completed');
  }

  static void _setupErrorHandling() {
    FlutterError.onError = (details) {
      FlutterError.presentError(details);
      _crashReporter.recordError(
        details.exception,
        details.stack,
        reason: 'FlutterError: ${details.exceptionAsString()}',
      );
    };

    PlatformDispatcher.instance.onError = (error, stack) {
      _crashReporter.recordError(error, stack, reason: 'PlatformDispatcher');
      return true;
    };
  }

  @override
  Widget build(BuildContext context) {
    return const App();
  }
}

/// Run the app inside [runZonedGuarded] with pre-initialized core services.
Future<void> runGuardedApp({
  required Widget Function(
    SharedPreferences sharedPreferences,
    ConnectivityService connectivity,
  )
  appBuilder,
  Environment environment = Environment.dev,
  bool? useMocks,
  CrashReporter? crashReporter,
}) async {
  await runZonedGuarded(
    () async {
      await AppBootstrap.initialize(
        environment: environment,
        useMocks: useMocks,
        crashReporter: crashReporter,
      );

      final sharedPreferences = await SharedPreferences.getInstance();
      final connectivityService = ConnectivityService();
      await connectivityService.initialize();

      const secureStorage = FlutterSecureStorage(
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      );
      await FreshInstallHandler.handleFreshInstall(
        prefs: sharedPreferences,
        secureStorage: secureStorage,
      );

      runApp(appBuilder(sharedPreferences, connectivityService));
    },
    (error, stack) {
      AppBootstrap._crashReporter.recordError(
        error,
        stack,
        reason: 'Uncaught zone error',
      );
    },
  );
}
