import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:riverpod_go_router_boilerplate/l10n/generated/app_localizations.dart';

/// A wrapper widget that shows a calm "No internet connection" banner when
/// connectivity is lost.
///
/// Uses a layout-safe [Column] with [AnimatedSize] and conditional
/// [MediaQuery.removePadding] so the banner pushes content down cleanly
/// instead of overlaying app bars or bottom navigation.
class ConnectivityWrapper extends ConsumerWidget {
  /// Creates a [ConnectivityWrapper] widget.
  const new({
    required this.child,
    this.bannerPosition = BannerPosition.top,
    this.showBanner = true,
    super.key,
  });

  /// The child widget to wrap.
  final Widget child;

  /// Position of the offline banner.
  final BannerPosition bannerPosition;

  /// Whether to show the banner (can be disabled if needed).
  final bool showBanner;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);

    if (!showBanner) return child;

    final banner = AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: bannerPosition == .top
          ? Alignment.topCenter
          : Alignment.bottomCenter,
      child: isOnline
          ? const SizedBox.shrink()
          : _OfflineBanner(bannerPosition: bannerPosition),
    );

    final body = Expanded(
      child: MediaQuery.removePadding(
        context: context,
        removeTop: !isOnline && bannerPosition == .top,
        removeBottom: !isOnline && bannerPosition == .bottom,
        child: child,
      ),
    );

    return Column(
      crossAxisAlignment: .stretch,
      children: bannerPosition == .top ? [banner, body] : [body, banner],
    );
  }
}

/// Position for the connectivity banner.
enum BannerPosition {
  /// Banner appears at the top of the screen.
  top,

  /// Banner appears at the bottom of the screen.
  bottom,
}

class _OfflineBanner extends StatelessWidget {
  const new({required this.bannerPosition});

  final BannerPosition bannerPosition;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);
    final label = l10n?.noInternetConnection ?? 'No internet connection';

    return Material(
      color: colorScheme.surfaceContainerHighest,
      child: SafeArea(
        top: bannerPosition == .top,
        bottom: bannerPosition == .bottom,
        child: Container(
          width: .infinity,
          padding: const .symmetric(horizontal: 16, vertical: 6),
          child: Row(
            mainAxisAlignment: .center,
            children: [
              Icon(
                Icons.wifi_off_rounded,
                color: colorScheme.onSurfaceVariant,
                size: 14,
              ),
              const HorizontalSpace.sm(),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: .w500,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A simple indicator widget for showing connectivity status inline.
///
/// Useful for showing in app bars or status sections.
class ConnectivityIndicator extends ConsumerWidget {
  /// Creates a [ConnectivityIndicator] widget.
  const new({
    this.onlineIcon = Icons.wifi,
    this.offlineIcon = Icons.wifi_off,
    this.size = 20,
    this.onlineColor,
    this.offlineColor,
    super.key,
  });

  /// Icon to show when online.
  final IconData onlineIcon;

  /// Icon to show when offline.
  final IconData offlineIcon;

  /// Size of the icon.
  final double size;

  /// Color when online (defaults to theme's primary color).
  final Color? onlineColor;

  /// Color when offline (defaults to error color).
  final Color? offlineColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);
    final colorScheme = context.theme.colorScheme;

    return Icon(
      isOnline ? onlineIcon : offlineIcon,
      size: size,
      color: isOnline
          ? (onlineColor ?? colorScheme.primary)
          : (offlineColor ?? colorScheme.error),
    );
  }
}

/// A wrapper that shows a custom widget when offline.
///
/// Useful for showing offline-specific UI or blocking functionality.
class OfflineAwareWidget extends ConsumerWidget {
  /// Creates an [OfflineAwareWidget].
  const new({
    required this.child,
    this.offlineChild,
    this.showChildWhenOffline = true,
    super.key,
  });

  /// Widget to show when online.
  final Widget child;

  /// Widget to show when offline (if [showChildWhenOffline] is false).
  final Widget? offlineChild;

  /// Whether to still show [child] when offline (with [offlineChild] overlay).
  final bool showChildWhenOffline;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isOnline = ref.watch(isOnlineProvider);

    if (isOnline) return child;

    if (showChildWhenOffline && offlineChild != null) {
      return Stack(children: [child, offlineChild!]);
    }

    return offlineChild ?? child;
  }
}
