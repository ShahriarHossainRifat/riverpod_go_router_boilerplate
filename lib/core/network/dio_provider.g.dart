// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dio_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Optional hook for wiring backend token refresh without coupling `core/`
/// to feature-layer auth implementations.

@ProviderFor(tokenRefreshCallback)
final tokenRefreshCallbackProvider = TokenRefreshCallbackProvider._();

/// Optional hook for wiring backend token refresh without coupling `core/`
/// to feature-layer auth implementations.

final class TokenRefreshCallbackProvider
    extends
        $FunctionalProvider<
          TokenRefreshCallback?,
          TokenRefreshCallback?,
          TokenRefreshCallback?
        >
    with $Provider<TokenRefreshCallback?> {
  /// Optional hook for wiring backend token refresh without coupling `core/`
  /// to feature-layer auth implementations.
  TokenRefreshCallbackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'tokenRefreshCallbackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$tokenRefreshCallbackHash();

  @$internal
  @override
  $ProviderElement<TokenRefreshCallback?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TokenRefreshCallback? create(Ref ref) {
    return tokenRefreshCallback(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TokenRefreshCallback? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TokenRefreshCallback?>(value),
    );
  }
}

String _$tokenRefreshCallbackHash() =>
    r'a1ed83fd9a33043a7a882a753512cca711dd1011';

/// Optional hook invoked when token refresh fails permanently.

@ProviderFor(onAuthFailureCallback)
final onAuthFailureCallbackProvider = OnAuthFailureCallbackProvider._();

/// Optional hook invoked when token refresh fails permanently.

final class OnAuthFailureCallbackProvider
    extends
        $FunctionalProvider<
          OnAuthFailureCallback?,
          OnAuthFailureCallback?,
          OnAuthFailureCallback?
        >
    with $Provider<OnAuthFailureCallback?> {
  /// Optional hook invoked when token refresh fails permanently.
  OnAuthFailureCallbackProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'onAuthFailureCallbackProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$onAuthFailureCallbackHash();

  @$internal
  @override
  $ProviderElement<OnAuthFailureCallback?> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  OnAuthFailureCallback? create(Ref ref) {
    return onAuthFailureCallback(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OnAuthFailureCallback? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OnAuthFailureCallback?>(value),
    );
  }
}

String _$onAuthFailureCallbackHash() =>
    r'398665136be2834426ab3956e88a7a6db0601eb4';

/// Monotonic counter incremented once whenever [AuthInterceptor] persists a
/// rotated access token after a single-flight refresh.
///
/// Downstream listeners (such as realtime clients) can listen to this counter
/// to reconnect with the rotated credential without coupling `core/` to
/// feature code. Do NOT `ref.watch` this inside [dio].

@ProviderFor(AccessTokenVersion)
final accessTokenVersionProvider = AccessTokenVersionProvider._();

/// Monotonic counter incremented once whenever [AuthInterceptor] persists a
/// rotated access token after a single-flight refresh.
///
/// Downstream listeners (such as realtime clients) can listen to this counter
/// to reconnect with the rotated credential without coupling `core/` to
/// feature code. Do NOT `ref.watch` this inside [dio].
final class AccessTokenVersionProvider
    extends $NotifierProvider<AccessTokenVersion, int> {
  /// Monotonic counter incremented once whenever [AuthInterceptor] persists a
  /// rotated access token after a single-flight refresh.
  ///
  /// Downstream listeners (such as realtime clients) can listen to this counter
  /// to reconnect with the rotated credential without coupling `core/` to
  /// feature code. Do NOT `ref.watch` this inside [dio].
  AccessTokenVersionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accessTokenVersionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accessTokenVersionHash();

  @$internal
  @override
  AccessTokenVersion create() => AccessTokenVersion();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$accessTokenVersionHash() =>
    r'a55cd0f9c8ac28875af7189928697c88c060e616';

/// Monotonic counter incremented once whenever [AuthInterceptor] persists a
/// rotated access token after a single-flight refresh.
///
/// Downstream listeners (such as realtime clients) can listen to this counter
/// to reconnect with the rotated credential without coupling `core/` to
/// feature code. Do NOT `ref.watch` this inside [dio].

abstract class _$AccessTokenVersion extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Provider for the main [Dio] HTTP client.
///
/// Uses native platform adapters in release mode:
/// - Android: Cronet (HTTP/3, QUIC, Brotli compression)
/// - iOS/macOS: NSURLSession (HTTP/3, system proxy support)

@ProviderFor(dio)
final dioProvider = DioProvider._();

/// Provider for the main [Dio] HTTP client.
///
/// Uses native platform adapters in release mode:
/// - Android: Cronet (HTTP/3, QUIC, Brotli compression)
/// - iOS/macOS: NSURLSession (HTTP/3, system proxy support)

final class DioProvider extends $FunctionalProvider<Dio, Dio, Dio>
    with $Provider<Dio> {
  /// Provider for the main [Dio] HTTP client.
  ///
  /// Uses native platform adapters in release mode:
  /// - Android: Cronet (HTTP/3, QUIC, Brotli compression)
  /// - iOS/macOS: NSURLSession (HTTP/3, system proxy support)
  DioProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'dioProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$dioHash();

  @$internal
  @override
  $ProviderElement<Dio> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Dio create(Ref ref) {
    return dio(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Dio value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Dio>(value),
    );
  }
}

String _$dioHash() => r'c7d87a21632a3817437558a399e89e5aceeb69a0';
