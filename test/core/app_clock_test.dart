import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';

void main() {
  group('appClockProvider & date helpers', () {
    test(
      'appClockProvider defaults to wall-clock time and supports overrides',
      () {
        final defaultContainer = ProviderContainer();
        addTearDown(defaultContainer.dispose);

        final before = DateTime.now();
        final actual = defaultContainer.read(appClockProvider)();
        final after = DateTime.now();

        expect(actual.isBefore(before), isFalse);
        expect(actual.isAfter(after), isFalse);

        final pinned = DateTime(2026, 12, 23, 17, 15);
        final pinnedContainer = ProviderContainer(
          overrides: [appClockProvider.overrideWithValue(() => pinned)],
        );
        addTearDown(pinnedContainer.dispose);

        expect(pinnedContainer.read(appClockProvider)(), pinned);
      },
    );

    test('dateOnly strips time components', () {
      expect(
        dateOnly(DateTime(2026, 12, 15, 23, 59, 58, 999)),
        DateTime(2026, 12, 15),
      );
    });

    test(
      'endOfMonth handles leap Feb, non-leap Feb, 30-day, and 31-day months',
      () {
        expect(endOfMonth(DateTime(2024, 2, 10)), DateTime(2024, 2, 29));
        expect(endOfMonth(DateTime(2026, 2, 10)), DateTime(2026, 2, 28));
        expect(endOfMonth(DateTime(2026, 4, 5)), DateTime(2026, 4, 30));
        expect(endOfMonth(DateTime(2026, 12, 15)), DateTime(2026, 12, 31));
        expect(endOfMonth(DateTime(2026, 1, 31)), DateTime(2026, 1, 31));
      },
    );

    test('dateDayKey formats zero-padded YYYY-MM-DD', () {
      expect(dateDayKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(dateDayKey(DateTime(2026, 12, 23)), '2026-12-23');
    });
  });
}
