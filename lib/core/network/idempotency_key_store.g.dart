// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'idempotency_key_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for [IdempotencyKeyStore] backed by [SharedPreferences].

@ProviderFor(idempotencyKeyStore)
final idempotencyKeyStoreProvider = IdempotencyKeyStoreProvider._();

/// Provider for [IdempotencyKeyStore] backed by [SharedPreferences].

final class IdempotencyKeyStoreProvider
    extends
        $FunctionalProvider<
          IdempotencyKeyStore,
          IdempotencyKeyStore,
          IdempotencyKeyStore
        >
    with $Provider<IdempotencyKeyStore> {
  /// Provider for [IdempotencyKeyStore] backed by [SharedPreferences].
  IdempotencyKeyStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'idempotencyKeyStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$idempotencyKeyStoreHash();

  @$internal
  @override
  $ProviderElement<IdempotencyKeyStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  IdempotencyKeyStore create(Ref ref) {
    return idempotencyKeyStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(IdempotencyKeyStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<IdempotencyKeyStore>(value),
    );
  }
}

String _$idempotencyKeyStoreHash() =>
    r'f7abdbf109d078b446189c4e8c38458b5f2d82f0';
