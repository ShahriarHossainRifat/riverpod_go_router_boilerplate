// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_flags.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Manages runtime [AppFlagsState] via Riverpod code generation.

@ProviderFor(AppFlags)
final appFlagsProvider = AppFlagsProvider._();

/// Manages runtime [AppFlagsState] via Riverpod code generation.
final class AppFlagsProvider
    extends $NotifierProvider<AppFlags, AppFlagsState> {
  /// Manages runtime [AppFlagsState] via Riverpod code generation.
  AppFlagsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appFlagsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appFlagsHash();

  @$internal
  @override
  AppFlags create() => AppFlags();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppFlagsState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppFlagsState>(value),
    );
  }
}

String _$appFlagsHash() => r'362279e6b2d035c1bccc8ee792e655e1e5113c9f';

/// Manages runtime [AppFlagsState] via Riverpod code generation.

abstract class _$AppFlags extends $Notifier<AppFlagsState> {
  AppFlagsState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppFlagsState, AppFlagsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppFlagsState, AppFlagsState>,
              AppFlagsState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
