// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for the app [GoRouter].
///
/// Built once and kept alive. Reactive redirects are driven via
/// `GoRouter.refreshListenable` fed by `ref.listen` — never `ref.watch` —
/// so auth or lifecycle changes never destroy and recreate the router.

@ProviderFor(appRouter)
final appRouterProvider = AppRouterProvider._();

/// Provider for the app [GoRouter].
///
/// Built once and kept alive. Reactive redirects are driven via
/// `GoRouter.refreshListenable` fed by `ref.listen` — never `ref.watch` —
/// so auth or lifecycle changes never destroy and recreate the router.

final class AppRouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// Provider for the app [GoRouter].
  ///
  /// Built once and kept alive. Reactive redirects are driven via
  /// `GoRouter.refreshListenable` fed by `ref.listen` — never `ref.watch` —
  /// so auth or lifecycle changes never destroy and recreate the router.
  AppRouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appRouterProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appRouterHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return appRouter(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$appRouterHash() => r'03f037507aa20adbb4f2cace789b79d38e645b81';
