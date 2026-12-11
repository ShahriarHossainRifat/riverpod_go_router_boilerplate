import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:riverpod_go_router_boilerplate/core/session/session.dart';

void main() {
  group('SessionService', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    test('validates active session correctly', () async {
      final sessionService = container.read(sessionServiceProvider);
      expect(await sessionService.validateSession(), false);

      container
          .read(sessionProvider.notifier)
          .setState(const SessionActive(userId: 'user_1'));
      expect(await sessionService.validateSession(), true);
    });

    test('calls all registered logout callbacks and executor on endSession in order', () async {
      final sessionService = container.read(sessionServiceProvider);
      final executionOrder = <int>[];
      var executorCalled = false;

      sessionService
        ..registerLogoutExecutor(() async {
          executorCalled = true;
        })
        ..addLogoutCallback((ref) => executionOrder.add(1))
        ..addLogoutCallback((ref) => executionOrder.add(2));

      await sessionService.endSession();

      expect(executionOrder, [1, 2]);
      expect(executorCalled, true);
    });

    test('removes registered logout callback correctly', () async {
      final sessionService = container.read(sessionServiceProvider);
      var called = false;
      void callback(Ref ref) {
        called = true;
      }

      sessionService
        ..addLogoutCallback(callback)
        ..removeLogoutCallback(callback);

      await sessionService.endSession();

      expect(called, false);
      expect(container.read(sessionStateProvider), isA<SessionInactive>());
    });
  });
}
