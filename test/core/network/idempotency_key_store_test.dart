import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final uuidV4Pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  late SharedPreferences prefs;
  late IdempotencyKeyStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = IdempotencyKeyStore(prefs);
  });

  group('IdempotencyKeyStore', () {
    test(
      'mints a valid UUID v4 and returns identical key across retries',
      () async {
        final first = await store.getOrCreate('checkout_2026_12_23_01');
        final retry = await store.getOrCreate('checkout_2026_12_23_01');

        expect(first, matches(uuidV4Pattern));
        expect(retry, equals(first));
      },
    );

    test(
      'coalesces concurrent getOrCreate calls for the same intent',
      () async {
        final results = await Future.wait([
          store.getOrCreate('concurrent_intent'),
          store.getOrCreate('concurrent_intent'),
          store.getOrCreate('concurrent_intent'),
        ]);

        expect(results.toSet(), hasLength(1));
        expect(results.first, matches(uuidV4Pattern));
      },
    );

    test('mints distinct keys for distinct intents', () async {
      final keyA = await store.getOrCreate('intent_order_a');
      final keyB = await store.getOrCreate('intent_order_b');

      expect(keyA, matches(uuidV4Pattern));
      expect(keyB, matches(uuidV4Pattern));
      expect(keyA, isNot(equals(keyB)));
    });

    test(
      'clear removes persisted key so next getOrCreate mints a fresh key',
      () async {
        final initial = await store.getOrCreate('payment_1');
        await store.clear('payment_1');
        final afterClear = await store.getOrCreate('payment_1');

        expect(afterClear, matches(uuidV4Pattern));
        expect(afterClear, isNot(equals(initial)));
      },
    );

    test('throws ArgumentError on empty intentId', () async {
      await expectLater(() => store.getOrCreate('   '), throwsArgumentError);
    });

    test('exposes canonical headerName and Riverpod provider', () async {
      expect(IdempotencyKeyStore.headerName, 'Idempotency-Key');

      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      final providedStore = container.read(idempotencyKeyStoreProvider);
      final key = await providedStore.getOrCreate('provider_intent');
      expect(key, matches(uuidV4Pattern));
    });
  });
}
