import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_go_router_boilerplate/core/utils/logger.dart';

part 'deep_link_service.g.dart';

/// Callback invoked when [DeepLinkService] resolves an incoming URI to an
/// in-app path (e.g. wired to `GoRouter.go` in `app/`).
typedef DeepLinkNavigator = void Function(String path);

/// Optional app-layer hook for deep link navigation, keeping `core/deep_link`
/// independent of `app/router`.
@Riverpod(keepAlive: true)
DeepLinkNavigator? deepLinkNavigator(Ref ref) => null;

/// Service for handling custom-scheme and HTTPS universal/app deep links.
@Riverpod(keepAlive: true)
class DeepLinkService extends _$DeepLinkService {
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  FutureOr<Uri?> build() async {
    _appLinks = AppLinks();
    _startLinkListener();
    ref.onDispose(_dispose);
    return await _getInitialLink();
  }

  Future<Uri?> _getInitialLink() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        _logger.i('App launched with deep link: $initialUri');
        _handleDeepLink(initialUri);
      }
      return initialUri;
    } on Object catch (e, stack) {
      _logger.e('Error getting initial link', error: e, stackTrace: stack);
      return null;
    }
  }

  void _startLinkListener() {
    _linkSubscription = _appLinks.uriLinkStream.listen(
      (uri) {
        _logger.i('Received deep link while running: $uri');
        _handleDeepLink(uri);
      },
      onError: (Object error) {
        _logger.e('Deep link stream error', error: error);
      },
    );
  }

  void _handleDeepLink(Uri uri) {
    final path = _convertToAppPath(uri);
    if (path == null) {
      _logger.w('Unknown deep link path: ${uri.path}');
      return;
    }
    ref.read(deepLinkNavigatorProvider)?.call(path);
    _logger.d('Resolved deep link path: $path');
  }

  String? _convertToAppPath(Uri uri) {
    if (uri.scheme == 'myapp') {
      if (uri.host.isEmpty && uri.path.isEmpty) {
        return '/';
      }
      if (uri.path.isEmpty || uri.path == '/') {
        return '/${uri.host}';
      }
      return '/${uri.host}${uri.path}';
    }

    if (uri.scheme == 'https' || uri.scheme == 'http') {
      return uri.path.isEmpty ? '/' : uri.path;
    }

    return uri.path.isEmpty ? null : uri.path;
  }

  void _dispose() {
    _linkSubscription?.cancel();
  }

  AppLogger get _logger => ref.read(loggerProvider);
}

/// Provider indicating whether the app was launched from a deep link.
@riverpod
bool wasLaunchedFromDeepLink(Ref ref) {
  final deepLinkState = ref.watch(deepLinkServiceProvider);
  return deepLinkState.value != null;
}
