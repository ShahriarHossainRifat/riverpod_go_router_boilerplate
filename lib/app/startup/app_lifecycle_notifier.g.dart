// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_lifecycle_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Notifier that manages app startup lifecycle and state transitions.

@ProviderFor(AppLifecycleNotifier)
final appLifecycleProvider = AppLifecycleNotifierProvider._();

/// Notifier that manages app startup lifecycle and state transitions.
final class AppLifecycleNotifierProvider
    extends $NotifierProvider<AppLifecycleNotifier, AppLifecycleState> {
  /// Notifier that manages app startup lifecycle and state transitions.
  AppLifecycleNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLifecycleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLifecycleNotifierHash();

  @$internal
  @override
  AppLifecycleNotifier create() => AppLifecycleNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLifecycleState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLifecycleState>(value),
    );
  }
}

String _$appLifecycleNotifierHash() =>
    r'acafcd0be2269fa4d6afae27cc30be2a72793483';

/// Notifier that manages app startup lifecycle and state transitions.

abstract class _$AppLifecycleNotifier extends $Notifier<AppLifecycleState> {
  AppLifecycleState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLifecycleState, AppLifecycleState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLifecycleState, AppLifecycleState>,
              AppLifecycleState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Current startup state.

@ProviderFor(currentStartupState)
final currentStartupStateProvider = CurrentStartupStateProvider._();

/// Current startup state.

final class CurrentStartupStateProvider
    extends $FunctionalProvider<StartupState, StartupState, StartupState>
    with $Provider<StartupState> {
  /// Current startup state.
  CurrentStartupStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'currentStartupStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentStartupStateHash();

  @$internal
  @override
  $ProviderElement<StartupState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  StartupState create(Ref ref) {
    return currentStartupState(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StartupState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StartupState>(value),
    );
  }
}

String _$currentStartupStateHash() =>
    r'f90e9b04007988584be1a3f1a080f58584600c66';

/// Whether app lifecycle initialization has completed.

@ProviderFor(isLifecycleInitialized)
final isLifecycleInitializedProvider = IsLifecycleInitializedProvider._();

/// Whether app lifecycle initialization has completed.

final class IsLifecycleInitializedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Whether app lifecycle initialization has completed.
  IsLifecycleInitializedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isLifecycleInitializedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isLifecycleInitializedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isLifecycleInitialized(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isLifecycleInitializedHash() =>
    r'fda054597751bdb584f1d96c4ddd41f16445c66d';
