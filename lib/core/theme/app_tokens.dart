import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';

/// Semantic design tokens exposed via [ThemeExtension].
///
/// Use `context.tokens` (or `Theme.of(context).extension<AppTokens>()!`)
/// instead of raw `Color(0x...)`, raw `EdgeInsets`, or hardcoded radii.
/// This keeps UI implementations logically decoupled from Figma pixels and
/// ensures light/dark theme switching works automatically.
@immutable
final class AppTokens extends ThemeExtension<AppTokens> {
  /// Creates an [AppTokens] set.
  const new({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.info,
    required this.onInfo,
    required this.spaceXs,
    required this.spaceSm,
    required this.spaceMd,
    required this.spaceLg,
    required this.spaceXl,
    required this.radiusSm,
    required this.radiusMd,
    required this.radiusLg,
    required this.radiusFull,
  });

  /// Light mode semantic tokens.
  static const AppTokens light = AppTokens(
    success: Color(0xFF15803D),
    onSuccess: Color(0xFFFFFFFF),
    warning: Color(0xFFB45309),
    onWarning: Color(0xFFFFFFFF),
    info: Color(0xFF0369A1),
    onInfo: Color(0xFFFFFFFF),
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 16,
    spaceLg: 24,
    spaceXl: 32,
    radiusSm: 8,
    radiusMd: 12,
    radiusLg: 16,
    radiusFull: 999,
  );

  /// Dark mode semantic tokens.
  static const AppTokens dark = AppTokens(
    success: Color(0xFF4ADE80),
    onSuccess: Color(0xFF052E16),
    warning: Color(0xFFFBBF24),
    onWarning: Color(0xFF451A03),
    info: Color(0xFF38BDF8),
    onInfo: Color(0xFF082F49),
    spaceXs: 4,
    spaceSm: 8,
    spaceMd: 16,
    spaceLg: 24,
    spaceXl: 32,
    radiusSm: 8,
    radiusMd: 12,
    radiusLg: 16,
    radiusFull: 999,
  );

  /// Semantic success status color.
  final Color success;

  /// Foreground color on [success].
  final Color onSuccess;

  /// Semantic warning status color.
  final Color warning;

  /// Foreground color on [warning].
  final Color onWarning;

  /// Semantic info status color.
  final Color info;

  /// Foreground color on [info].
  final Color onInfo;

  /// Extra-small spacing token (4).
  final double spaceXs;

  /// Small spacing token (8).
  final double spaceSm;

  /// Medium spacing token (16).
  final double spaceMd;

  /// Large spacing token (24).
  final double spaceLg;

  /// Extra-large spacing token (32).
  final double spaceXl;

  /// Small border radius token (8).
  final double radiusSm;

  /// Medium border radius token (12).
  final double radiusMd;

  /// Large border radius token (16).
  final double radiusLg;

  /// Pill / full border radius token (999).
  final double radiusFull;

  @override
  AppTokens copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? info,
    Color? onInfo,
    double? spaceXs,
    double? spaceSm,
    double? spaceMd,
    double? spaceLg,
    double? spaceXl,
    double? radiusSm,
    double? radiusMd,
    double? radiusLg,
    double? radiusFull,
  }) {
    return AppTokens(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      spaceXs: spaceXs ?? this.spaceXs,
      spaceSm: spaceSm ?? this.spaceSm,
      spaceMd: spaceMd ?? this.spaceMd,
      spaceLg: spaceLg ?? this.spaceLg,
      spaceXl: spaceXl ?? this.spaceXl,
      radiusSm: radiusSm ?? this.radiusSm,
      radiusMd: radiusMd ?? this.radiusMd,
      radiusLg: radiusLg ?? this.radiusLg,
      radiusFull: radiusFull ?? this.radiusFull,
    );
  }

  @override
  AppTokens lerp(covariant ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      spaceXs: lerpDouble(spaceXs, other.spaceXs, t)!,
      spaceSm: lerpDouble(spaceSm, other.spaceSm, t)!,
      spaceMd: lerpDouble(spaceMd, other.spaceMd, t)!,
      spaceLg: lerpDouble(spaceLg, other.spaceLg, t)!,
      spaceXl: lerpDouble(spaceXl, other.spaceXl, t)!,
      radiusSm: lerpDouble(radiusSm, other.radiusSm, t)!,
      radiusMd: lerpDouble(radiusMd, other.radiusMd, t)!,
      radiusLg: lerpDouble(radiusLg, other.radiusLg, t)!,
      radiusFull: lerpDouble(radiusFull, other.radiusFull, t)!,
    );
  }
}

/// Convenience accessor for [AppTokens] on [BuildContext].
extension AppTokensContext on BuildContext {
  /// Returns the current [AppTokens] from the nearest [Theme].
  AppTokens get tokens =>
      Theme.of(this).extension<AppTokens>() ?? AppTokens.light;
}
