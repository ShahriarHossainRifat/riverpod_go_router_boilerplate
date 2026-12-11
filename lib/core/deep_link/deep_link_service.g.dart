// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deep_link_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Optional app-layer hook for deep link navigation, keeping `core/deep_link`
/// independent of `app/router`.

@ProviderFor(deepLinkNavigator)
final deepLinkNavigatorProvider = DeepLinkNavigatorProvider._();

/// Optional app-layer hook for deep link navigation, keeping `core/deep_link`
/// independent of `app/router`.

final class DeepLinkNavigatorProvider
    extends
        $FunctionalProvider<
          DeepLinkNavigator?,
          DeepLinkNavigator?,
          DeepLinkNavigator?
        >
    with $Provider<DeepLinkNavigator?> {
  /// Optional app-layer hook for deep link navigation, keeping `core/deep_link`
  /// independent of `app/router`.
  DeepLinkNavigatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deepLinkNavigatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deepLinkNavigatorHash();

  @$internal
  @override
  $ProviderElement<DeepLinkNavigator?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeepLinkNavigator? create(Ref ref) {
    return deepLinkNavigator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeepLinkNavigator? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeepLinkNavigator?>(value),
    );
  }
}

String _$deepLinkNavigatorHash() => r'649e3fe1720f491cc7c57c29e1b7e1455e00d672';

/// Service for handling custom-scheme and HTTPS universal/app deep links.

@ProviderFor(DeepLinkService)
final deepLinkServiceProvider = DeepLinkServiceProvider._();

/// Service for handling custom-scheme and HTTPS universal/app deep links.
final class DeepLinkServiceProvider
    extends $AsyncNotifierProvider<DeepLinkService, Uri?> {
  /// Service for handling custom-scheme and HTTPS universal/app deep links.
  DeepLinkServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deepLinkServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deepLinkServiceHash();

  @$internal
  @override
  DeepLinkService create() => DeepLinkService();
}

String _$deepLinkServiceHash() => r'771e534ac207c0c6fdd6a5de04299a3a6aa2da87';

/// Service for handling custom-scheme and HTTPS universal/app deep links.

abstract class _$DeepLinkService extends $AsyncNotifier<Uri?> {
  FutureOr<Uri?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Uri?>, Uri?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Uri?>, Uri?>,
              AsyncValue<Uri?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Provider indicating whether the app was launched from a deep link.

@ProviderFor(wasLaunchedFromDeepLink)
final wasLaunchedFromDeepLinkProvider = WasLaunchedFromDeepLinkProvider._();

/// Provider indicating whether the app was launched from a deep link.

final class WasLaunchedFromDeepLinkProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Provider indicating whether the app was launched from a deep link.
  WasLaunchedFromDeepLinkProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'wasLaunchedFromDeepLinkProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$wasLaunchedFromDeepLinkHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return wasLaunchedFromDeepLink(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$wasLaunchedFromDeepLinkHash() =>
    r'853bb4942d07ab5fd16f2504fa041c81a44b76d0';
