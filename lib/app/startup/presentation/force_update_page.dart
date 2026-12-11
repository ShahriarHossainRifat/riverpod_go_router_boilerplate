import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_go_router_boilerplate/core/config/app_flags.dart';
import 'package:riverpod_go_router_boilerplate/core/extensions/context_extensions.dart';
import 'package:riverpod_go_router_boilerplate/core/widgets/buttons.dart';
import 'package:riverpod_go_router_boilerplate/core/widgets/spacing.dart';

/// Force update page shown when app version is below minimum required.
class ForceUpdatePage extends ConsumerWidget {
  /// Creates a [ForceUpdatePage] widget.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(appFlagsProvider);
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
                  color: colorScheme.primaryContainer,
                  shape: .circle,
                ),
                child: Icon(
                  Icons.system_update,
                  size: 64,
                  color: colorScheme.primary,
                ),
              ),
              const VerticalSpace.xl(),
              Text(
                'Update Required',
                style: textTheme.headlineMedium?.copyWith(fontWeight: .bold),
                textAlign: .center,
              ),
              const VerticalSpace.md(),
              Text(
                flags.minimumVersion != null
                    ? 'Version ${flags.minimumVersion} or newer is required to continue.'
                    : 'A new version of the app is available. Please update to continue.',
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: .center,
              ),
              const Spacer(),
              AppButton(
                size: .large,
                onPressed: () {
                  // Wire to your store URL via url_launcher when publishing.
                },
                icon: Icons.download,
                label: 'Update Now',
              ),
              const VerticalSpace.md(),
            ],
          ),
        ),
      ),
    );
  }
}
