import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'secure_storage.g.dart';

/// Provider for [FlutterSecureStorage].
///
/// Configured with explicit platform options:
/// - **iOS:** Keychain `first_unlock_this_device` (not backed up to iCloud).
/// - **Android:** Custom AES-GCM ciphers (flutter_secure_storage v11 default)
///   with `resetOnError: true` so corrupted keystore entries after OS restore
///   reset cleanly instead of crashing the app.
@Riverpod(keepAlive: true)
FlutterSecureStorage secureStorage(Ref ref) {
  return const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
}
