import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/connectivity.dart';

class _MockConnectivity extends Mock implements Connectivity;

void main() {
  group('ConnectivityService', () {
    late _MockConnectivity mockConnectivity;
    late StreamController<List<ConnectivityResult>> changesController;

    setUp(() {
      mockConnectivity = _MockConnectivity();
      changesController =
          StreamController<List<ConnectivityResult>>.broadcast();
      when(() => mockConnectivity.onConnectivityChanged)
          .thenAnswer((_) => changesController.stream);
    });

    tearDown(() async {
      await changesController.close();
    });

    test(
      'replays initial online status and filters duplicate events',
      () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.wifi]);

        final service = ConnectivityService(connectivity: mockConnectivity);
        addTearDown(service.dispose);

        expect(service.lastStatus, isNull);

        final emitted = <ConnectivityStatus>[];
        final sub = service.watchStatus().listen(emitted.add);
        addTearDown(sub.cancel);

        await Future<void>.delayed(Duration.zero);
        expect(service.lastStatus, ConnectivityStatus.connected);
        expect(emitted, [ConnectivityStatus.connected]);

        // Duplicate online event must be filtered out.
        changesController.add([ConnectivityResult.mobile]);
        await Future<void>.delayed(Duration.zero);
        expect(emitted, [ConnectivityStatus.connected]);

        // Transition to disconnected and back.
        changesController.add([ConnectivityResult.none]);
        await Future<void>.delayed(Duration.zero);
        expect(service.lastStatus, ConnectivityStatus.disconnected);
        changesController.add([ConnectivityResult.wifi]);
        await Future<void>.delayed(Duration.zero);
        expect(service.lastStatus, ConnectivityStatus.connected);
        expect(emitted, [
          ConnectivityStatus.connected,
          ConnectivityStatus.disconnected,
          ConnectivityStatus.connected,
        ]);
      },
    );

    test(
      'replays cold-start offline status immediately to new subscribers',
      () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.none]);

        final service = ConnectivityService(connectivity: mockConnectivity);
        addTearDown(service.dispose);

        await service.initialize();
        expect(service.lastStatus, ConnectivityStatus.disconnected);

        // Late subscriber still receives initial offline snapshot.
        final first = await service.watchStatus().first;
        expect(first, ConnectivityStatus.disconnected);
      },
    );

    test(
      'falls back to connected when MissingPluginException is thrown',
      () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenThrow(MissingPluginException('no plugin'));
        when(() => mockConnectivity.onConnectivityChanged)
            .thenThrow(MissingPluginException('no plugin'));

        final service = ConnectivityService(connectivity: mockConnectivity);
        addTearDown(service.dispose);

        await service.initialize();
        expect(service.lastStatus, ConnectivityStatus.connected);
        expect(await service.watchStatus().first, ConnectivityStatus.connected);
      },
    );

    test(
      'isOnlineProvider honors cached lastStatus while stream loads',
      () async {
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) async => [ConnectivityResult.none]);

        final service = ConnectivityService(connectivity: mockConnectivity);
        addTearDown(service.dispose);
        await service.initialize();

        final container = ProviderContainer(
          overrides: [connectivityServiceProvider.overrideWithValue(service)],
        );
        addTearDown(container.dispose);

        expect(container.read(isOnlineProvider), isFalse);
      },
    );

    test(
      'canceling watchStatus during initialize does not leak listener or emit',
      () async {
        final initCompleter = Completer<List<ConnectivityResult>>();
        when(() => mockConnectivity.checkConnectivity())
            .thenAnswer((_) => initCompleter.future);

        final service = ConnectivityService(connectivity: mockConnectivity);
        addTearDown(service.dispose);

        final emitted = <ConnectivityStatus>[];
        final sub = service.watchStatus().listen(emitted.add);
        await sub.cancel();

        initCompleter.complete([ConnectivityResult.wifi]);
        await Future<void>.delayed(Duration.zero);
        changesController.add([ConnectivityResult.none]);
        await Future<void>.delayed(Duration.zero);

        expect(emitted, isEmpty);
      },
    );
  });
}
