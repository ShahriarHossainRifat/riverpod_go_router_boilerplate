import 'dart:async';

import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/storage/shared_preferences_provider.dart';

part 'theme_notifier.g.dart';

/// Theme mode notifier for managing and persisting the app theme.
@Riverpod(keepAlive: true)
class ThemeNotifier extends _$ThemeNotifier {
  static const String _themeKey = 'theme_mode';

  @override
  ThemeMode build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final themeIndex = prefs.getInt(_themeKey);
    if (themeIndex != null &&
        themeIndex >= 0 &&
        themeIndex < ThemeMode.values.length) {
      return ThemeMode.values[themeIndex];
    }
    return ThemeMode.system;
  }

  /// Set the theme mode and persist the choice.
  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setInt(_themeKey, mode.index);
  }

  /// Cycle through light -> dark -> system themes.
  void toggleTheme() {
    final newMode = switch (state) {
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.dark => ThemeMode.system,
      ThemeMode.system => ThemeMode.light,
    };
    unawaited(setThemeMode(newMode));
  }

  /// Set light theme.
  void setLight() => unawaited(setThemeMode(.light));

  /// Set dark theme.
  void setDark() => unawaited(setThemeMode(.dark));

  /// Set system theme.
  void setSystem() => unawaited(setThemeMode(.system));
}

/// Backward-compatible alias for [themeProvider].
ThemeNotifierProvider get themeNotifierProvider => themeProvider;
