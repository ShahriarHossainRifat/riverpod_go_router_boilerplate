import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';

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

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: loading ?? () => const LoadingWidget(),
      error: error ?? (e, st) => AppErrorWidget.fromError(error: e),
      skipLoadingOnRefresh: skipLoadingOnRefresh,
      skipLoadingOnReload: skipLoadingOnReload,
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
class AppErrorWidget extends StatelessWidget {
  /// Creates an [AppErrorWidget].
  const new({
    required this.message,
    super.key,
    this.onRetry,
    this.icon = Icons.error_outline,
  });

  /// Builds an [AppErrorWidget] from an error object.
  factory fromError({required Object error, VoidCallback? onRetry}) {
    final message = error is AppException ? error.message : error.toString();
    return AppErrorWidget(message: message, onRetry: onRetry);
  }

  /// Error message to display.
  final String message;

  /// Optional retry callback.
  final VoidCallback? onRetry;

  /// Icon displayed above the message.
  final IconData icon;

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
              size: AppConstants.onboardingIconSize,
              color: theme.colorScheme.error,
            ),
            const VerticalSpace.md(),
            Text('Something went wrong', style: theme.textTheme.titleMedium),
            const VerticalSpace.sm(),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onRetry != null) ...[
              const VerticalSpace.lg(),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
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
