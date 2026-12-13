import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../games/presentation/providers/game_catalog_providers.dart';

enum LearningPromptResult { skip, learnFirst }

/// Shows the first-access learning prompt sheet.
/// Returns null if dismissed without choosing.
Future<LearningPromptResult?> showLearningPromptSheet(
  BuildContext context, {
  required String gameId,
}) {
  return showModalBottomSheet<LearningPromptResult>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _LearningPromptSheet(gameId: gameId),
  );
}

class _LearningPromptSheet extends ConsumerWidget {
  final String gameId;
  const _LearningPromptSheet({required this.gameId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(gameCatalogProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    final gameSummary =
        catalogAsync.valueOrNull?.where((g) => g.id == gameId).firstOrNull;
    final accent = gameSummary != null
        ? colorFromHex(gameSummary.accent)
        : theme.colorScheme.primary;
    final gameIcon = gameSummary != null
        ? getIconFromString(gameSummary.iconCode)
        : Icons.style_rounded;
    final gameName = gameSummary?.name ?? gameId;

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg + bottomInset,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: const BorderRadius.all(Radius.circular(18)),
                border: Border.all(
                    color: accent.withValues(alpha: 0.45), width: 1.5),
              ),
              child: Icon(gameIcon, color: accent, size: 30),
            ),
            const SizedBox(height: AppSpacing.lg),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                children: [
                  TextSpan(
                    text: '${l10n.learnPromptQuestionLead}\n',
                    style: AppTypography.bodyMuted(context),
                  ),
                  TextSpan(
                    text: l10n.learnPromptQuestionGame(gameName),
                    style: AppTypography.headline(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.learnPromptDescription,
              style: AppTypography.bodyMuted(context),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () =>
                    Navigator.of(context).pop(LearningPromptResult.learnFirst),
                icon: const Icon(Icons.school_outlined),
                label: Text(l10n.learnPromptTeachMe),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdAll,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () =>
                    Navigator.of(context).pop(LearningPromptResult.skip),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.mdAll,
                  ),
                  side: BorderSide(
                    color:
                        theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(l10n.learnPromptAlreadyKnow),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
