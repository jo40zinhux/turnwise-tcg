import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_semantic_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';

enum LinkProvider { google, apple }

enum GuestSignOutChoice { link, signOut }

enum ExistingAccountChoice { merge, discard }

/// Sheet com os provedores para o convidado vincular a conta.
Future<LinkProvider?> showLinkAccountSheet(BuildContext context) {
  return showModalBottomSheet<LinkProvider>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => const _LinkAccountSheet(),
  );
}

class _LinkAccountSheet extends StatelessWidget {
  const _LinkAccountSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.guestLinkAccount,
              style: AppTypography.headline(context),
            ),
            AppSpacing.gapSm,
            Text(
              context.l10n.guestLinkSheetMessage,
              style: AppTypography.bodyMuted(context),
            ),
            AppSpacing.gapLg,
            _ProviderButton(
              icon: Icons.g_mobiledata_rounded,
              label: context.l10n.guestLinkGoogle,
              onPressed: () => Navigator.pop(context, LinkProvider.google),
            ),
            AppSpacing.gapMd,
            _ProviderButton(
              icon: Icons.apple_rounded,
              label: context.l10n.guestLinkApple,
              onPressed: () => Navigator.pop(context, LinkProvider.apple),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProviderButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _ProviderButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 28),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.surfaceColor,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(color: Colors.white12),
        ),
      ),
    );
  }
}

/// Saída do convidado: vincular (principal) ou sair apagando os dados.
Future<GuestSignOutChoice?> showGuestSignOutDialog(
  BuildContext context, {
  required int matchCount,
}) {
  return showDialog<GuestSignOutChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        ctx.l10n.guestSignOutTitle,
        style: AppTypography.title(ctx),
      ),
      content: Text(
        ctx.l10n.guestSignOutMessage(matchCount),
        style: AppTypography.bodyMuted(ctx),
      ),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      actionsOverflowDirection: VerticalDirection.up,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(ctx.l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, GuestSignOutChoice.signOut),
          style: TextButton.styleFrom(foregroundColor: ctx.semantic.danger),
          child: Text(ctx.l10n.guestSignOutConfirm),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, GuestSignOutChoice.link),
          child: Text(ctx.l10n.guestLinkAccount),
        ),
      ],
    ),
  );
}

/// A conta escolhida já existe: levar as partidas do convidado ou não.
Future<ExistingAccountChoice?> showExistingAccountDialog(
  BuildContext context, {
  required int matchCount,
}) {
  return showDialog<ExistingAccountChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(
        ctx.l10n.guestExistingTitle,
        style: AppTypography.title(ctx),
      ),
      content: Text(
        ctx.l10n.guestExistingMessage(matchCount),
        style: AppTypography.bodyMuted(ctx),
      ),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      actionsOverflowDirection: VerticalDirection.up,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(ctx.l10n.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ExistingAccountChoice.discard),
          child: Text(ctx.l10n.guestExistingDiscard),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, ExistingAccountChoice.merge),
          child: Text(ctx.l10n.guestExistingMerge),
        ),
      ],
    ),
  );
}
