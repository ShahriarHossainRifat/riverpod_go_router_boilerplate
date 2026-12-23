// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_clock.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Injectable application clock defaulting to [DateTime.now].
///
/// Override in tests via `appClockProvider.overrideWithValue(() => ...)` for
/// deterministic date/time assertions.

@ProviderFor(appClock)
final appClockProvider = AppClockProvider._();

/// Injectable application clock defaulting to [DateTime.now].
///
/// Override in tests via `appClockProvider.overrideWithValue(() => ...)` for
/// deterministic date/time assertions.

final class AppClockProvider
    extends $FunctionalProvider<AppClock, AppClock, AppClock>
    with $Provider<AppClock> {
  /// Injectable application clock defaulting to [DateTime.now].
  ///
  /// Override in tests via `appClockProvider.overrideWithValue(() => ...)` for
  /// deterministic date/time assertions.
  AppClockProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appClockProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appClockHash();

  @$internal
  @override
  $ProviderElement<AppClock> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppClock create(Ref ref) {
    return appClock(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppClock value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppClock>(value),
    );
  }
}

String _$appClockHash() => r'ced582bc972e12805fc501960538ebd07b14a4b6';
