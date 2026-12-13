import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/services/guest_account_actions.dart';
import '../../auth/providers/auth_providers.dart';
import 'providers/feedback_preferences_providers.dart';
import '../../../core/l10n/l10n.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(feedbackPreferencesProvider);
    final isGuest = ref.watch(isGuestProvider);

    return Scaffold(
      appBar: AppBar(
        title:
            Text(context.l10n.navSettings, style: AppTypography.title(context)),
      ),
      body: SafeArea(
        child: ListView(
          padding: AppSpacing.screen,
          children: [
            Text(context.l10n.settingsExperience,
                style: AppTypography.label(context)),
            AppSpacing.gapSm,
            Card(
              elevation: 0,
              margin: EdgeInsets.zero,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadius.mdAll,
                side: BorderSide(
                  color: Theme.of(context)
                      .colorScheme
                      .outlineVariant
                      .withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  SwitchListTile(
                    title: Text(context.l10n.settingsHaptics),
                    subtitle: Text(context.l10n.settingsHapticsDescription),
                    value: prefs.hapticEnabled,
                    onChanged: (value) => ref
                        .read(feedbackPreferencesProvider.notifier)
                        .setHapticEnabled(value),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(context.l10n.settingsKeepScreenAwake),
                    subtitle: Text(
                      context.l10n.settingsKeepScreenAwakeDescription,
                    ),
                    value: prefs.keepScreenAwake,
                    onChanged: (value) => ref
                        .read(feedbackPreferencesProvider.notifier)
                        .setKeepScreenAwake(value),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    title: Text(context.l10n.settingsSounds),
                    subtitle: Text(context.l10n.settingsSoundsDescription),
                    value: prefs.soundEnabled,
                    onChanged: (value) => ref
                        .read(feedbackPreferencesProvider.notifier)
                        .setSoundEnabled(value),
                  ),
                ],
              ),
            ),
            AppSpacing.gapXl,
            Text(context.l10n.settingsAccount,
                style: AppTypography.label(context)),
            AppSpacing.gapSm,
            if (isGuest) ...[
              Text(
                context.l10n.settingsGuestTitle,
                style: AppTypography.cardTitle(context),
              ),
              AppSpacing.gapXs,
              Text(
                context.l10n.settingsGuestMessage,
                style: AppTypography.bodyMuted(context),
              ),
              AppSpacing.gapMd,
              FilledButton.icon(
                onPressed: () => GuestAccountActions.of(context).link(context),
                icon: const Icon(Icons.link_rounded),
                label: Text(context.l10n.guestLinkAccount),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                ),
              ),
              AppSpacing.gapMd,
            ],
            OutlinedButton.icon(
              onPressed: () => isGuest
                  ? GuestAccountActions.of(context).signOut(context)
                  : _confirmLogout(context, ref),
              icon: const Icon(Icons.logout_rounded),
              label: Text(context.l10n.settingsSignOut),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.settingsSignOutTitle,
            style: AppTypography.title(ctx)),
        content: Text(
          ctx.l10n.settingsSignOutMessage,
          style: AppTypography.bodyMuted(ctx),
        ),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.l10n.settingsSignOutConfirm),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await ref.read(authRepositoryProvider).signOut();
      if (context.mounted) context.goNamed('login');
    }
  }
}
