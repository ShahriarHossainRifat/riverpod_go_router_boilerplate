import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/app/startup/app_lifecycle_notifier.dart';
import 'package:riverpod_go_router_boilerplate/core/config/app_flags.dart';
import 'package:riverpod_go_router_boilerplate/core/extensions/context_extensions.dart';
import 'package:riverpod_go_router_boilerplate/core/widgets/spacing.dart';

/// Maintenance page shown when the app is under scheduled maintenance.
class MaintenancePage extends ConsumerWidget {
  /// Creates a [MaintenancePage] widget.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maintenanceMessage = ref.watch(
      appFlagsProvider.select((s) => s.maintenanceMessage),
    );
    final colorScheme = context.colorScheme;
    final textTheme = context.textTheme;

    return Scaffold(
      body: SafeArea(
        child: ResponsivePadding(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
          child: Column(
            mainAxisAlignment: .center,
            children: [
              const Spacer(),
              Container(
                padding: const .all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  shape: .circle,
                ),
                child: Icon(
                  Icons.construction_rounded,
                  size: 64,
                  color: colorScheme.secondary,
                ),
              ),
              const VerticalSpace.xl(),
              Text(
                'Under Maintenance',
                style: textTheme.headlineMedium?.copyWith(fontWeight: .bold),
                textAlign: .center,
              ),
              const VerticalSpace.md(),
              Text(
                maintenanceMessage ??
                    "We're currently performing scheduled maintenance. "
                        'Please check back shortly.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
              const Spacer(),
              SizedBox(
                width: .infinity,
                child: OutlinedButton.icon(
                  onPressed: () => ref
                      .read(appLifecycleNotifierProvider.notifier)
                      .reevaluate(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                  style: OutlinedButton.styleFrom(
                    padding: const .symmetric(vertical: AppSpacing.md),
                  ),
                ),
              ),
              const VerticalSpace.md(),
            ],
          ),
        ),
      ),
    );
  }
}
