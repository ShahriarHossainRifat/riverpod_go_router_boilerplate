import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/app/app.dart';
import 'package:riverpod_go_router_boilerplate/config/env_config.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() {
    EnvConfig.initialize(environment: Environment.dev);
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('App boots without crashing', (tester) async {
    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();

      await tester.pumpWidget(
        ProviderScope(
          retry: appProviderRetry,
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: const App(),
        ),
      );

      await Future<void>.delayed(const Duration(seconds: 1));
      await tester.pump();
    });

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
