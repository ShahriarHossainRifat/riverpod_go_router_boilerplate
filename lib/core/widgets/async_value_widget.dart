import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:riverpod_go_router_boilerplate/l10n/generated/app_localizations.dart';

/// Renders loading, error, or data states for a Riverpod [AsyncValue].
class AsyncValueWidget<T> extends StatelessWidget {
  /// Creates an [AsyncValueWidget].
  const new({
    required this.value,
    required this.data,
    super.key,
    this.loading,
    this.error,
    this.skipLoadingOnRefresh = true,
    this.skipLoadingOnReload = false,
    this.preserveDataOnError = false,
  });

  /// The async value to render.
  final AsyncValue<T> value;

  /// Builder for the data state.
  final Widget Function(T data) data;

  /// Optional builder for the loading state.
  final Widget Function()? loading;

  /// Optional builder for the error state.
  final Widget Function(Object error, StackTrace stackTrace)? error;

  /// Whether to skip the loading indicator during refresh.
  final bool skipLoadingOnRefresh;

  /// Whether to skip the loading indicator during reload.
  final bool skipLoadingOnReload;

  /// When true and a previous value is available, keeps rendering the stale
  /// data instead of a full-page error if a background refresh fails.
  final bool preserveDataOnError;

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: loading ?? () => const LoadingWidget(),
      error: error ?? (e, st) => AppErrorWidget.fromError(error: e),
      skipLoadingOnRefresh: skipLoadingOnRefresh,
      skipLoadingOnReload: skipLoadingOnReload,
      skipError: preserveDataOnError,
    );
  }
}

/// Centered loading indicator with optional message.
class LoadingWidget extends StatelessWidget {
  /// Creates a [LoadingWidget].
  const new({super.key, this.size = 36, this.strokeWidth = 3, this.message});

  /// Diameter of the progress indicator.
  final double size;

  /// Stroke width of the progress indicator.
  final double strokeWidth;

  /// Optional label shown below the indicator.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(strokeWidth: strokeWidth),
          ),
          if (message != null) ...[
            const VerticalSpace.md(),
            Text(
              message!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Error state widget with optional retry action.
///
/// When the error is a no-connection [NetworkException] (or a
/// [NetworkException] while [isOnlineProvider] reports offline), renders a calm
/// offline state (soft wifi-off icon and localized offline copy) instead of
/// error-red styling used for server or unexpected failures.
class AppErrorWidget extends StatelessWidget {
  /// Creates an [AppErrorWidget].
  const new({
    required this.message,
    super.key,
    this.onRetry,
    this.icon = Icons.error_outline,
    this.isOffline = false,
    this.isNetworkError = false,
  });

  /// Builds an [AppErrorWidget] from an error object.
  factory fromError({required Object error, VoidCallback? onRetry}) {
    final isOffline = error is NetworkException && error.isNoConnection;
    final message = error is AppException ? error.message : error.toString();
    return AppErrorWidget(
      message: message,
      onRetry: onRetry,
      isOffline: isOffline,
      isNetworkError: error is NetworkException,
    );
  }

  /// Error message to display.
  final String message;

  /// Optional retry callback.
  final VoidCallback? onRetry;

  /// Icon displayed above the message.
  final IconData icon;

  /// Whether this error explicitly represents a device offline state.
  final bool isOffline;

  /// Whether this error originated from a [NetworkException].
  final bool isNetworkError;

  @override
  Widget build(BuildContext context) {
    // Explicit exception offline state always wins over connectivity hints.
    if (isOffline) {
      return _buildContent(context, effectiveOffline: true);
    }

    if (isNetworkError) {
      var hasProviderScope = true;
      try {
        ProviderScope.containerOf(context, listen: false);
      } on Object {
        hasProviderScope = false;
      }
      if (hasProviderScope) {
        return Consumer(
          builder: (context, ref, _) {
            final isOnline = ref.watch(isOnlineProvider);
            return _buildContent(context, effectiveOffline: !isOnline);
          },
        );
      }
    }

    return _buildContent(context, effectiveOffline: false);
  }

  Widget _buildContent(BuildContext context, {required bool effectiveOffline}) {
    final theme = context.theme;
    final colorScheme = theme.colorScheme;
    final l10n = Localizations.of<AppLocalizations>(context, AppLocalizations);

    if (effectiveOffline) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.wifi_off_rounded,
                  size: 32,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const VerticalSpace.md(),
              Text(
                l10n?.offlineErrorTitle ?? "You're offline",
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const VerticalSpace.sm(),
              Text(
                l10n?.offlineErrorSubtitle ??
                    'Check your internet connection and try again.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (onRetry != null) ...[
                const VerticalSpace.lg(),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(l10n?.retry ?? 'Retry'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: AppConstants.onboardingIconSize,
              color: colorScheme.error,
            ),
            const VerticalSpace.md(),
            Text(
              l10n?.somethingWentWrong ?? 'Something went wrong',
              style: theme.textTheme.titleMedium,
            ),
            const VerticalSpace.sm(),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            if (onRetry != null) ...[
              const VerticalSpace.lg(),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n?.retry ?? 'Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Empty state widget with optional call-to-action.
class EmptyWidget extends StatelessWidget {
  /// Creates an [EmptyWidget].
  const new({
    required this.message,
    super.key,
    this.icon = Icons.inbox_outlined,
    this.action,
    this.actionLabel,
  });

  /// Message describing the empty state.
  final String message;

  /// Icon displayed above the message.
  final IconData icon;

  /// Optional action callback.
  final VoidCallback? action;

  /// Label for the optional action button.
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: AppConstants.iconSizeXXL,
              color: theme.colorScheme.outline,
            ),
            const VerticalSpace.md(),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (action != null && actionLabel != null) ...[
              const VerticalSpace.lg(),
              AppButton(onPressed: action, label: actionLabel!),
            ],
          ],
        ),
      ),
    );
  }
}
