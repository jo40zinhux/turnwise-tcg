import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/observability/app_analytics_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/icon_mapper.dart';
import '../../../shared/widgets/async_value_body.dart';
import '../../games/presentation/providers/game_catalog_providers.dart';
import 'providers/learning_providers.dart';
import 'widgets/learning_section_card.dart';

class LearnGameScreen extends ConsumerWidget {
  final String gameId;
  final bool showStartMatch;

  const LearnGameScreen({
    super.key,
    required this.gameId,
    this.showStartMatch = true,
  });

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

    return Scaffold(
      appBar: AppBar(
        title: Text(gameName, style: AppTypography.title(context)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: showStartMatch
          ? _StartMatchFab(
              gameId: gameId,
              accent: accent,
              contentVersion: contentAsync.valueOrNull?.version,
            )
          : null,
      body: SafeArea(
        child: AsyncValueBody(
          value: contentAsync,
          onRetry: () => ref.invalidate(gameLearningContentProvider(gameId)),
          data: (content) {
            return CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: _GameHeader(
                    gameName: gameName,
                    icon: gameIcon,
                    accent: accent,
                    sectionCount: content.sections.length,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.md,
                    AppSpacing.lg,
                    showStartMatch ? 100 : AppSpacing.xl,
                  ),
                  sliver: SliverList.separated(
                    itemCount: content.sections.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final section = content.sections[index];
                      return LearningSectionCard(
                        section: section,
                        accent: accent,
                        initiallyExpanded: index == 0,
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _GameHeader extends StatelessWidget {
  final String gameName;
  final IconData icon;
  final Color accent;
  final int sectionCount;

  const _GameHeader({
    required this.gameName,
    required this.icon,
    required this.accent,
    required this.sectionCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.sm,
        AppSpacing.lg,
        AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                accent.withValues(alpha: 0.2),
                theme.colorScheme.surface,
              ),
              borderRadius: const BorderRadius.all(Radius.circular(16)),
              border:
                  Border.all(color: accent.withValues(alpha: 0.45), width: 1.5),
            ),
            child: Icon(icon, color: accent, size: 28),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.learnBasicRules,
                  style: AppTypography.caption(context),
                  maxLines: 1,
                ),
                const SizedBox(height: 2),
                Text(
                  gameName,
                  style: AppTypography.cardTitle(context),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  context.l10n.learnTopicsSummary(sectionCount),
                  style: AppTypography.caption(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StartMatchFab extends ConsumerWidget {
  final String gameId;
  final Color accent;
  final int? contentVersion;

  const _StartMatchFab({
    required this.gameId,
    required this.accent,
    required this.contentVersion,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => _startMatch(context, ref),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(context.l10n.learnStartMatch),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startMatch(BuildContext context, WidgetRef ref) async {
    if (contentVersion != null) {
      await ref
          .read(learningProgressProvider(gameId).notifier)
          .markCompleted(contentVersion: contentVersion!);
    }
    ref
        .read(appAnalyticsProvider)
        .logLearningMatchStartedFromHub(gameId: gameId);
    if (!context.mounted) return;
    context.goNamed('match', pathParameters: {'gameId': gameId});
  }
}
