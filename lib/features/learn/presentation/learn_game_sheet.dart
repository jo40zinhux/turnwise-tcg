import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../shared/widgets/async_value_body.dart';
import '../../games/presentation/providers/game_catalog_providers.dart';
import 'providers/learning_providers.dart';
import 'widgets/learning_section_card.dart';

/// Shows a modal bottom sheet with the learning hub for use inside a match.
/// Does NOT navigate away from the current route.
Future<void> showLearnGameSheet(BuildContext context,
    {required String gameId}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => _LearnGameSheet(gameId: gameId),
  );
}

class _LearnGameSheet extends ConsumerWidget {
  final String gameId;
  const _LearnGameSheet({required this.gameId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contentAsync = ref.watch(gameLearningContentProvider(gameId));
    final catalogAsync = ref.watch(gameCatalogProvider);
    final theme = Theme.of(context);

    final gameSummary =
        catalogAsync.valueOrNull?.where((g) => g.id == gameId).firstOrNull;
    final accent = gameSummary != null
        ? colorFromHex(gameSummary.accent)
        : theme.colorScheme.primary;
    final gameIcon = gameSummary != null
        ? getIconFromString(gameSummary.iconCode)
        : Icons.style_rounded;
    final gameName = gameSummary?.name ?? gameId;

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Column(
          children: [
            _SheetHandle(),
            _SheetHeader(
              gameName: gameName,
              icon: gameIcon,
              accent: accent,
            ),
            Expanded(
              child: AsyncValueBody(
                value: contentAsync,
                data: (content) => ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.sm,
                    AppSpacing.lg,
                    AppSpacing.xl,
                  ),
                  itemCount: content.sections.length,
                  separatorBuilder: (_, __) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, index) => LearningSectionCard(
                    section: content.sections[index],
                    accent: accent,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SheetHandle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final String gameName;
  final IconData icon;
  final Color accent;

  const _SheetHeader({
    required this.gameName,
    required this.icon,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.18),
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              border: Border.all(color: accent.withValues(alpha: 0.4)),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.learnBasicRules,
                  style: AppTypography.cardTitle(context),
                ),
                Text(
                  gameName,
                  style: AppTypography.caption(context),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.of(context).pop(),
            tooltip: context.l10n.commonClose,
          ),
        ],
      ),
    );
  }
}
