import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/constants/storage_keys.dart';
import 'package:riverpod_go_router_boilerplate/core/storage/shared_preferences_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

part 'idempotency_key_store.g.dart';

/// Provider for [IdempotencyKeyStore] backed by [SharedPreferences].
@Riverpod(keepAlive: true)
IdempotencyKeyStore idempotencyKeyStore(Ref ref) {
  return IdempotencyKeyStore(ref.watch(sharedPreferencesProvider));
}

/// Persists one UUID v4 `Idempotency-Key` per user mutation intent so network
/// timeout retries reuse the exact same key until a terminal `2xx`/`4xx`
/// outcome calls [clear].
///
/// Note: Always call [clear] once a terminal response is received. Unbounded
/// persistence of stale intent IDs can cause later unrelated mutations to be
/// deduplicated by the server if the same `intentId` is reused.
class IdempotencyKeyStore {
  /// Creates an [IdempotencyKeyStore].
  new(this._prefs, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  /// HTTP header name expected by backend idempotent mutation endpoints.
  static const String headerName = 'Idempotency-Key';

  final SharedPreferences _prefs;
  final Uuid _uuid;
  final Map<String, Future<String>> _inFlight = {};
  final Map<String, int> _clearEpochs = {};

  /// Return the persisted UUID v4 key for [intentId], or mint and persist a new
  /// one using [Uuid.v4].
  ///
  /// Concurrent calls for the same [intentId] share the same in-flight mint
  /// operation so two keys are never generated for one intent.
  Future<String> getOrCreate(String intentId) {
    final normalizedIntent = intentId.trim();
    if (normalizedIntent.isEmpty) {
      return Future.error(
        ArgumentError.value(
          intentId,
          'intentId',
          'Idempotency intentId must not be empty',
        ),
      );
    }

    final existingInFlight = _inFlight[normalizedIntent];
    if (existingInFlight != null) {
      return existingInFlight;
    }

    final future = _getOrCreateImpl(normalizedIntent);
    _inFlight[normalizedIntent] = future;
    return future.whenComplete(() {
      if (identical(_inFlight[normalizedIntent], future)) {
        _inFlight.remove(normalizedIntent);
      }
    });
  }

  Future<String> _getOrCreateImpl(String normalizedIntent) async {
    final storageKey = _storageKey(normalizedIntent);
    final startEpoch = _clearEpochs[normalizedIntent] ?? 0;
    final existing = _prefs.getString(storageKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final minted = _uuid.v4();
    await _prefs.setString(storageKey, minted);
    // Avoid leaving a stale key behind if clear() raced while persisting.
    if ((_clearEpochs[normalizedIntent] ?? 0) != startEpoch) {
      await _prefs.remove(storageKey);
    }
    return minted;
  }

  /// Remove the persisted key for [intentId] after a terminal response.
  Future<void> clear(String intentId) async {
    final normalizedIntent = intentId.trim();
    if (normalizedIntent.isEmpty) {
      return;
    }
    _clearEpochs[normalizedIntent] = (_clearEpochs[normalizedIntent] ?? 0) + 1;
    await _prefs.remove(_storageKey(normalizedIntent));
  }

  String _storageKey(String intentId) =>
      '${PrefsKeys.idempotencyKeyPrefix}$intentId';
}
