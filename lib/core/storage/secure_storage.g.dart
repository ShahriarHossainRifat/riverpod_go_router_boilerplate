// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'secure_storage.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Provider for [FlutterSecureStorage].
///
/// Configured with explicit platform options:
/// - **iOS:** Keychain `first_unlock_this_device` (not backed up to iCloud).
/// - **Android:** Custom AES-GCM ciphers (flutter_secure_storage v11 default)
///   with `resetOnError: true` so corrupted keystore entries after OS restore
///   reset cleanly instead of crashing the app.

@ProviderFor(secureStorage)
final secureStorageProvider = SecureStorageProvider._();

/// Provider for [FlutterSecureStorage].
///
/// Configured with explicit platform options:
/// - **iOS:** Keychain `first_unlock_this_device` (not backed up to iCloud).
/// - **Android:** Custom AES-GCM ciphers (flutter_secure_storage v11 default)
///   with `resetOnError: true` so corrupted keystore entries after OS restore
///   reset cleanly instead of crashing the app.

final class SecureStorageProvider
    extends
        $FunctionalProvider<
          FlutterSecureStorage,
          FlutterSecureStorage,
          FlutterSecureStorage
        >
    with $Provider<FlutterSecureStorage> {
  /// Provider for [FlutterSecureStorage].
  ///
  /// Configured with explicit platform options:
  /// - **iOS:** Keychain `first_unlock_this_device` (not backed up to iCloud).
  /// - **Android:** Custom AES-GCM ciphers (flutter_secure_storage v11 default)
  ///   with `resetOnError: true` so corrupted keystore entries after OS restore
  ///   reset cleanly instead of crashing the app.
  SecureStorageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'secureStorageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$secureStorageHash();

  @$internal
  @override
  $ProviderElement<FlutterSecureStorage> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  FlutterSecureStorage create(Ref ref) {
    return secureStorage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FlutterSecureStorage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FlutterSecureStorage>(value),
    );
  }
}

String _$secureStorageHash() => r'9356d0fef4c2be37e533cedbe96d26fb57d78fe4';
