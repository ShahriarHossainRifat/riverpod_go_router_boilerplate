// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Feature-agnostic session state holder.
///
/// Auth implementations push state transitions into [Session] via
/// `ref.read(sessionProvider.notifier).setState(...)`, keeping `core/session`
/// completely decoupled from `features/auth`.

@ProviderFor(Session)
final sessionProvider = SessionProvider._();

/// Feature-agnostic session state holder.
///
/// Auth implementations push state transitions into [Session] via
/// `ref.read(sessionProvider.notifier).setState(...)`, keeping `core/session`
/// completely decoupled from `features/auth`.
final class SessionProvider extends $NotifierProvider<Session, SessionState> {
  /// Feature-agnostic session state holder.
  ///
  /// Auth implementations push state transitions into [Session] via
  /// `ref.read(sessionProvider.notifier).setState(...)`, keeping `core/session`
  /// completely decoupled from `features/auth`.
  SessionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionHash();

  @$internal
  @override
  Session create() => Session();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionState>(value),
    );
  }
}

String _$sessionHash() => r'7679715f7f8c613cca46b500ae54a2247802f1c1';

/// Feature-agnostic session state holder.
///
/// Auth implementations push state transitions into [Session] via
/// `ref.read(sessionProvider.notifier).setState(...)`, keeping `core/session`
/// completely decoupled from `features/auth`.

abstract class _$Session extends $Notifier<SessionState> {
  SessionState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<SessionState, SessionState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<SessionState, SessionState>,
              SessionState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Reactive read-only view of the current [SessionState].

@ProviderFor(sessionState)
final sessionStateProvider = SessionStateProvider._();

/// Reactive read-only view of the current [SessionState].

final class SessionStateProvider
    extends $FunctionalProvider<SessionState, SessionState, SessionState>
    with $Provider<SessionState> {
  /// Reactive read-only view of the current [SessionState].
  SessionStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionStateProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionStateHash();

  @$internal
  @override
  $ProviderElement<SessionState> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SessionState create(Ref ref) {
    return sessionState(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionState>(value),
    );
  }
}

String _$sessionStateHash() => r'b6461623bdcd62d2ca6a6585a185a63104b85028';

/// Convenience boolean indicating whether the user is authenticated.

@ProviderFor(isAuthenticated)
final isAuthenticatedProvider = IsAuthenticatedProvider._();

/// Convenience boolean indicating whether the user is authenticated.

final class IsAuthenticatedProvider
    extends $FunctionalProvider<bool, bool, bool>
    with $Provider<bool> {
  /// Convenience boolean indicating whether the user is authenticated.
  IsAuthenticatedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'isAuthenticatedProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$isAuthenticatedHash();

  @$internal
  @override
  $ProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  bool create(Ref ref) {
    return isAuthenticated(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$isAuthenticatedHash() => r'cb61c7154a132ca14562b2e4d4430efd11c43add';

/// Provider for [SessionService].

@ProviderFor(sessionService)
final sessionServiceProvider = SessionServiceProvider._();

/// Provider for [SessionService].

final class SessionServiceProvider
    extends $FunctionalProvider<SessionService, SessionService, SessionService>
    with $Provider<SessionService> {
  /// Provider for [SessionService].
  SessionServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sessionServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sessionServiceHash();

  @$internal
  @override
  $ProviderElement<SessionService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SessionService create(Ref ref) {
    return sessionService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SessionService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SessionService>(value),
    );
  }
}

String _$sessionServiceHash() => r'2afeb5b340ab3d3cf2c13cd83635c32679438aba';
