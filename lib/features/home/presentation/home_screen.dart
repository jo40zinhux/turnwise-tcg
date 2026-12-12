import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/observability/app_analytics_provider.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/error_state_view.dart';
import '../../learn/presentation/learn_prompt_sheet.dart';
import '../../learn/presentation/providers/learning_providers.dart';
import '../../match/presentation/providers/match_providers.dart';
import '../../match/presentation/providers/match_session_providers.dart';
import '../../match/presentation/utils/dismiss_active_match_dialog.dart';
import '../../games/presentation/providers/game_catalog_providers.dart';
import 'widgets/home_dashboard_content.dart';
import 'widgets/home_dashboard_skeleton.dart';
import '../../../core/l10n/l10n.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogAsync = ref.watch(gameCatalogProvider);
    final activeSession = ref.watch(activeMatchSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.appTitle, style: AppTypography.title(context)),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: context.l10n.navSettings,
            onPressed: () => context.goNamed('settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: catalogAsync.when(
          loading: () => const SingleChildScrollView(
            padding: AppSpacing.screenHorizontal,
            child: HomeDashboardSkeleton(),
          ),
          error: (error, _) => ErrorStateView(
            message: context.l10n.homeLoadGamesError,
            retryLabel: context.l10n.commonRetry,
            onRetry: () => ref.invalidate(gameCatalogProvider),
          ),
          data: (games) {
            if (games.isEmpty) {
              return EmptyStateView(
                icon: Icons.style_outlined,
                title: context.l10n.homeNoGamesTitle,
                message: context.l10n.homeNoGamesMessage,
              );
            }

            return HomeDashboardContent(
              games: games,
              activeSession: activeSession,
              onGameTap: (gameId) => _handleGameTap(context, ref, gameId),
              onGameLearn: (gameId) => _openLearnHub(context, ref, gameId),
              onDismissActiveSession: () => _confirmDismissActiveSession(
                context,
                ref,
                activeSession!.gameId,
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _handleGameTap(
    BuildContext context,
    WidgetRef ref,
    String gameId,
  ) async {
    final shouldPrompt = ref.read(shouldPromptLearningProvider(gameId));

    if (shouldPrompt) {
      ref.read(appAnalyticsProvider).logLearningPromptShown(gameId: gameId);
      if (!context.mounted) return;

      final result = await showLearningPromptSheet(context, gameId: gameId);
      if (!context.mounted) return;

      if (result == LearningPromptResult.learnFirst) {
        ref.read(appAnalyticsProvider).logLearningPromptAnswered(
              gameId: gameId,
              answer: 'learn_first',
            );
        await ref
            .read(learningProgressProvider(gameId).notifier)
            .markPromptSeen();
        if (!context.mounted) return;
        ref.read(appAnalyticsProvider).logLearningHubOpened(gameId: gameId);
        context.pushNamed('learnGame', pathParameters: {'gameId': gameId});
        return;
      }

      if (result == LearningPromptResult.skip) {
        ref.read(appAnalyticsProvider).logLearningPromptAnswered(
              gameId: gameId,
              answer: 'skip',
            );
        await ref
            .read(learningProgressProvider(gameId).notifier)
            .markSkippedIntro();
        if (!context.mounted) return;
      } else {
        // Dismissed without answering — don't navigate
        return;
      }
    }

    if (!context.mounted) return;
    context.goNamed('match', pathParameters: {'gameId': gameId});
  }

  void _openLearnHub(BuildContext context, WidgetRef ref, String gameId) {
    ref.read(appAnalyticsProvider).logLearningHubOpened(gameId: gameId);
    context.pushNamed('learnGame', pathParameters: {'gameId': gameId});
  }

  Future<void> _confirmDismissActiveSession(
    BuildContext context,
    WidgetRef ref,
    String gameId,
  ) async {
    final confirmed = await confirmDismissActiveMatch(context);
    if (!confirmed) return;
    await dismissActiveMatch(ref, gameId);
  }
}
