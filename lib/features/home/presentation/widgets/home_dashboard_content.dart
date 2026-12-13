import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../games/domain/game_summary.dart';
import '../../../match/domain/match_session.dart';
import '../../../../shared/widgets/resume_match_banner.dart';
import 'all_games_section.dart';
import 'home_dashboard_header.dart';
import 'home_dashboard_shortcuts.dart';
import 'home_dashboard_stats_section.dart';
import 'home_game_carousel.dart';
import 'home_section_header.dart';
import 'recent_games_section.dart';
import '../../domain/recent_game_summary.dart';
import '../providers/home_dashboard_providers.dart';
import '../providers/guest_link_banner_provider.dart';
import '../../../auth/presentation/services/guest_account_actions.dart';
import '../../../auth/providers/auth_providers.dart';
import '../../../match_history/presentation/providers/match_history_providers.dart';
import 'guest_link_banner.dart';
import '../../../../core/l10n/l10n.dart';

/// Dashboard body: hero, resume, stats, shortcuts, recent games, full catalog.
class HomeDashboardContent extends ConsumerWidget {
  final List<GameSummary> games;
  final MatchSession? activeSession;
  final void Function(String gameId) onGameTap;
  final void Function(String gameId)? onGameLearn;
  final VoidCallback onDismissActiveSession;

  const HomeDashboardContent({
    super.key,
    required this.games,
    required this.activeSession,
    required this.onGameTap,
    this.onGameLearn,
    required this.onDismissActiveSession,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resumeGameName = ref.watch(resumeGameNameProvider);
    final recentGamesAsync = ref.watch(recentGamesProvider);
    final session = activeSession;
    // Um convite por vez: "Retomar partida" tem prioridade.
    final hasResume = session != null && resumeGameName != null;
    final showGuestLink = !hasResume && ref.watch(showGuestLinkBannerProvider);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: AppSpacing.screenHorizontal.copyWith(
            top: AppSpacing.lg,
            bottom: AppSpacing.xl,
          ),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              HomeDashboardHeader(
                hasActiveSession: session != null,
                resumeGameName: resumeGameName,
              ),
              if (session != null && resumeGameName != null) ...[
                AppSpacing.gapLg,
                ResumeMatchBanner(
                  gameName: resumeGameName,
                  onResume: () => onGameTap(session.gameId),
                  onDismiss: onDismissActiveSession,
                ),
              ],
              if (showGuestLink) ...[
                AppSpacing.gapLg,
                GuestLinkBanner(
                  matchCount:
                      ref.watch(matchHistoryCountProvider).valueOrNull ?? 0,
                  onLink: () => GuestAccountActions.of(context).link(context),
                  onDismiss: () {
                    final userId = ref.read(currentUserIdProvider);
                    if (userId == null) return;
                    ref
                        .read(guestLinkBannerDismissedProvider(userId).notifier)
                        .dismiss();
                  },
                ),
              ],
              AppSpacing.gapLg,
              const HomeDashboardStatsSection(),
              AppSpacing.gapLg,
              HomeDashboardShortcuts(
                shortcuts: [
                  HomeDashboardShortcut(
                    icon: Icons.history_rounded,
                    label: context.l10n.navHistory,
                    onTap: () => context.goNamed('history'),
                  ),
                  HomeDashboardShortcut(
                    icon: Icons.emoji_events_outlined,
                    label: context.l10n.navAchievements,
                    onTap: () => context.goNamed('achievements'),
                  ),
                  HomeDashboardShortcut(
                    icon: Icons.bar_chart_rounded,
                    label: context.l10n.navStats,
                    onTap: () => context.goNamed('stats'),
                  ),
                ],
              ),
              AppSpacing.gapLg,
              _RecentGamesDashboardSection(
                recentGamesAsync: recentGamesAsync,
                onGameTap: onGameTap,
                onGameLearn: onGameLearn,
              ),
              AppSpacing.gapLg,
              AllGamesSection(
                games: games,
                onGameTap: onGameTap,
                onGameLearn: onGameLearn,
              ),
            ]),
          ),
        ),
      ],
    );
  }
}

class _RecentGamesDashboardSection extends StatelessWidget {
  final AsyncValue<List<RecentGameSummary>> recentGamesAsync;
  final void Function(String gameId) onGameTap;
  final void Function(String gameId)? onGameLearn;

  const _RecentGamesDashboardSection({
    required this.recentGamesAsync,
    required this.onGameTap,
    this.onGameLearn,
  });

  @override
  Widget build(BuildContext context) {
    return recentGamesAsync.when(
      loading: () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeSectionHeader(title: context.l10n.homeRecentGames),
          AppSpacing.gapMd,
          SizedBox(
            height: HomeGameCarousel.height,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        ],
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (recentGames) {
        if (recentGames.isEmpty) return const SizedBox.shrink();
        return RecentGamesSection(
          games: recentGames,
          onGameTap: onGameTap,
          onGameLearn: onGameLearn,
        );
      },
    );
  }
}
