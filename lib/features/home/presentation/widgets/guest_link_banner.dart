import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Convite discreto para o convidado vincular a conta. Usa superfície neutra
/// (o roxo fica para "Retomar partida") e um único botão.
class GuestLinkBanner extends StatelessWidget {
  final int matchCount;
  final VoidCallback onLink;
  final VoidCallback onDismiss;

  const GuestLinkBanner({
    super.key,
    required this.matchCount,
    required this.onLink,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.mdAll,
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  Icons.cloud_off_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    context.l10n.guestBannerTitle,
                    style: AppTypography.cardTitle(context),
                  ),
                ),
                IconButton(
                  onPressed: onDismiss,
                  icon: const Icon(Icons.close, size: 20),
                  tooltip: context.l10n.guestBannerDismiss,
                ),
              ],
            ),
            AppSpacing.gapXs,
            Text(
              context.l10n.guestBannerMessage(matchCount),
              style: AppTypography.bodyMuted(context),
            ),
            AppSpacing.gapMd,
            OutlinedButton(
              onPressed: onLink,
              child: Text(context.l10n.guestLinkAccount),
            ),
          ],
        ),
      ),
    );
  }
}
