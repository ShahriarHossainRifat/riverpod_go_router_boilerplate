import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity.g.dart';

/// Represents the current network connectivity state.
enum ConnectivityStatus {
  /// Device has an active network connection.
  connected,

  /// Device has no network connection.
  disconnected,
}

/// Service for monitoring network connectivity changes.
///
/// Exposes a stream of [ConnectivityStatus] that replays the current status
/// immediately on subscription (including cold-start offline) and utility
/// methods for checking the current connection state.
class ConnectivityService {
  /// Creates a [ConnectivityService] instance.
  ///
  /// Pass a custom [connectivity] instance in tests to avoid platform channel
  /// calls.
  new({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  final _statusController = StreamController<ConnectivityStatus>.broadcast();
  ConnectivityStatus? _lastStatus;
  Future<void>? _initFuture;
  bool _initialized = false;

  /// Cached latest connectivity status, or `null` before [initialize] runs.
  ConnectivityStatus? get lastStatus => _lastStatus;

  /// Stream emitting initial connectivity status followed by distinct updates.
  Stream<ConnectivityStatus> get statusStream => watchStatus();

  static ConnectivityStatus _mapResults(List<ConnectivityResult> results) {
    final hasConnection = results.any(
      (result) => result != ConnectivityResult.none,
    );
    return hasConnection ? .connected : .disconnected;
  }

  /// Initializes connectivity monitoring and caches the initial status.
  ///
  /// Safe to call multiple times; concurrent calls share the same initialization
  /// future.
  Future<void> initialize() {
    return _initFuture ??= _performInitialize();
  }

  Future<void> _performInitialize() async {
    if (_initialized) return;
    try {
      var initialStatus = ConnectivityStatus.connected;
      try {
        final results = await _connectivity.checkConnectivity();
        initialStatus = _mapResults(results);
      } on MissingPluginException {
        // Tests without mocked connectivity_plus channels stay online by default.
        initialStatus = .connected;
      }
      _lastStatus = initialStatus;
      if (!_statusController.isClosed) {
        _statusController.add(initialStatus);
      }

      try {
        _subscription ??= _connectivity.onConnectivityChanged.listen(
          _emitStatus,
          onError: (_) {},
        );
      } on MissingPluginException {
        // No platform stream available in headless widget tests.
      }
      _initialized = true;
    } on Object {
      // Allow future initialize() retries if a transient error occurred.
      _initFuture = null;
      rethrow;
    }
  }

  /// Yields the current [ConnectivityStatus] immediately (initializing if
  /// needed) and then emits distinct connectivity updates.
  Stream<ConnectivityStatus> watchStatus() {
    late final StreamController<ConnectivityStatus> controller;
    StreamSubscription<ConnectivityStatus>? sub;
    ConnectivityStatus? previous;
    var cancelled = false;

    controller = StreamController<ConnectivityStatus>(
      onListen: () async {
        if (!_initialized) {
          await initialize();
        }
        if (cancelled || controller.isClosed) return;
        final initial = _lastStatus ?? .connected;
        previous = initial;
        controller.add(initial);

        sub = _statusController.stream.listen(
          (next) {
            if (next != previous && !controller.isClosed) {
              previous = next;
              controller.add(next);
            }
          },
          onError: controller.addError,
          onDone: () {
            if (!controller.isClosed) {
              controller.close();
            }
          },
        );
      },
      onCancel: () {
        cancelled = true;
        return sub?.cancel();
      },
    );

    return controller.stream;
  }

  void _emitStatus(List<ConnectivityResult> results) {
    final next = _mapResults(results);
    _lastStatus = next;
    if (!_statusController.isClosed) {
      _statusController.add(next);
    }
  }

  /// Returns whether the device is currently connected to a network.
  Future<bool> isConnected() async {
    final results = await _connectivity.checkConnectivity();
    return results.any((result) => result != .none);
  }

  /// Disposes resources used by this service.
  void dispose() {
    _subscription?.cancel();
    _statusController.close();
  }
}

/// Provides a singleton [ConnectivityService] instance.
@Riverpod(keepAlive: true)
ConnectivityService connectivityService(Ref ref) {
  final service = ConnectivityService();
  ref.onDispose(service.dispose);
  return service;
}

/// Provides a stream of [ConnectivityStatus] updates with immediate initial
/// replay.
@Riverpod(keepAlive: true)
Stream<ConnectivityStatus> connectivityStatus(Ref ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.watchStatus();
}

/// Indicates whether the device is currently online.
///
/// Defaults to `true` while the connectivity state is loading or unavailable,
/// while honoring a cached [ConnectivityService.lastStatus] if already known.
@Riverpod(keepAlive: true)
bool isOnline(Ref ref) {
  final service = ref.watch(connectivityServiceProvider);
  final status = ref.watch(connectivityStatusProvider);
  return status.maybeWhen(
    data: (s) => s == .connected,
    orElse: () => service.lastStatus != .disconnected,
  );
}
