import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_clock.g.dart';

/// Clock function returning the current local [DateTime].
typedef AppClock = DateTime Function();

/// Injectable application clock defaulting to [DateTime.now].
///
/// Override in tests via `appClockProvider.overrideWithValue(() => ...)` for
/// deterministic date/time assertions.
@Riverpod(keepAlive: true)
AppClock appClock(Ref ref) => DateTime.now;

/// Returns a local [DateTime] truncated to midnight (`00:00:00`) for [dt].
DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

/// Returns the last calendar day of [dt]'s month at midnight.
///
/// Safely handles 28/29-day Februaries as well as 30-day and 31-day months.
DateTime endOfMonth(DateTime dt) => DateTime(dt.year, dt.month + 1, 0);

/// Returns an ISO-style calendar key (`YYYY-MM-DD`) for [dt] so multi-week
/// windows never collide on repeated weekdays.
String dateDayKey(DateTime dt) {
  final y = dt.year.toString().padLeft(4, '0');
  final m = dt.month.toString().padLeft(2, '0');
  final d = dt.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}
