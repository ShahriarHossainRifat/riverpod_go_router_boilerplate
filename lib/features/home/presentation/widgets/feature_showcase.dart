import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_go_router_boilerplate/app/router/routes.dart';
import 'package:riverpod_go_router_boilerplate/core/core.dart';
import 'package:riverpod_go_router_boilerplate/features/home/presentation/widgets/feedback_demo_buttons.dart';
import 'package:riverpod_go_router_boilerplate/features/home/presentation/widgets/showcase_item.dart';
import 'package:riverpod_go_router_boilerplate/l10n/generated/app_localizations.dart';

/// A clean showcase widget demonstrating key boilerplate primitives.
class FeatureShowcase extends ConsumerWidget {
  /// Creates a [FeatureShowcase] instance.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);

    return Card(
      child: ResponsivePadding(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: theme.colorScheme.primary,
                  size: AppConstants.iconSizeMD,
                ),
                const HorizontalSpace.sm(),
                Text(
                  l10n.featureShowcase,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const VerticalSpace.sm(),
            Text(
              l10n.featureShowcaseDescription,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const VerticalSpace.lg(),
            ShowcaseItem(
              title: l10n.feedbackDemo,
              description: l10n.feedbackDemoDescription,
              child: FeedbackDemoButtons(ref: ref),
            ),
            const VerticalSpace.md(),
            ShowcaseItem(
              title: l10n.dialogDemo,
              description: l10n.dialogDemoDescription,
              child: AppButton(
                variant: .text,
                onPressed: () => _showConfirmDialog(context, l10n),
                icon: Icons.question_answer_outlined,
                label: l10n.showDialog,
              ),
            ),
            const VerticalSpace.md(),
            ShowcaseItem(
              title: l10n.navigationDemo,
              description: l10n.navigationDemoDescription,
              child: AppButton(
                onPressed: () => const SettingsRoute().go(context),
                icon: Icons.settings_outlined,
                label: l10n.goToSettings,
              ),
            ),
            const VerticalSpace.md(),
            ShowcaseItem(
              title: '404 Route Demo',
              description: 'Verify GoRouter errorBuilder fallback page.',
              child: AppButton(
                variant: .secondary,
                onPressed: () => context.push('/invalid_route'),
                label: 'Open Unknown Route',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showConfirmDialog(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: l10n.dialogConfirmTitle,
      message: l10n.dialogConfirmMessage,
      confirmText: l10n.dialogConfirmButton,
      cancelText: l10n.cancel,
    );

    if (confirmed == true && context.mounted) {
      context.showSnackBar(l10n.dialogConfirmed);
    }
  }
}
