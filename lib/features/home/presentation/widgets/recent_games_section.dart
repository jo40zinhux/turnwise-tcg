import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/color_utils.dart';
import '../../../../core/utils/icon_mapper.dart';
import '../../../games/domain/game_summary.dart';
import '../../../games/presentation/providers/game_catalog_providers.dart';
import '../../domain/recent_game_summary.dart';
import '../providers/home_carousel_hint_provider.dart';
import 'home_game_carousel.dart';
import 'home_games_grid_sheet.dart';
import 'home_section_header.dart';
import '../../../../core/l10n/l10n.dart';

class RecentGamesSection extends ConsumerWidget {
  final List<RecentGameSummary> games;
  final void Function(String gameId) onGameTap;
  final void Function(String gameId)? onGameLearn;

  const RecentGamesSection({
    super.key,
    required this.games,
    required this.onGameTap,
    this.onGameLearn,
  });

  static const int _seeAllThreshold = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (games.isEmpty) return const SizedBox.shrink();

    final catalog = ref.watch(gameCatalogProvider).valueOrNull ?? [];
    final catalogById = {for (final game in catalog) game.id: game};
    final hintNotifier = ref.read(homeCarouselScrollHintSeenProvider.notifier);
    final showSeeAll = games.length > _seeAllThreshold;

    List<HomeGamesGridEntry> gridEntries() {
      return [
        for (final recent in games)
          _gridEntryFor(context, recent, catalogById, Theme.of(context)),
      ];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeSectionHeader(
          title: context.l10n.homeRecentGamesCount(games.length),
          actionLabel: showSeeAll ? context.l10n.commonSeeAll : null,
          onAction: showSeeAll
              ? () {
                  hintNotifier.markHintSeen();
                  showHomeGamesGridSheet(
                    context,
                    title: context.l10n.homeRecentGames,
                    games: gridEntries(),
                    onGameTap: onGameTap,
                    onGameLearn: onGameLearn,
                  );
                }
              : null,
        ),
        AppSpacing.gapMd,
        HomeGameCarouselStrip(
          itemCount: games.length,
          itemBuilder: (context, index) {
            final recent = games[index];
            final catalogGame = catalogById[recent.gameId];
            final theme = Theme.of(context);
            final accent = catalogGame != null
                ? colorFromHex(catalogGame.accent)
                : theme.colorScheme.primary;
            final icon = catalogGame != null
                ? getIconFromString(catalogGame.iconCode)
                : Icons.sports_esports_outlined;

            return HomeGameCarouselCard(
              title: recent.gameName,
              subtitle: context.l10n.homeMatchCount(recent.recentMatchCount),
              icon: icon,
              accent: accent,
              variant: HomeGameCardVariant.recent,
              onTap: () => onGameTap(recent.gameId),
              onLongPress: onGameLearn == null
                  ? null
                  : () => onGameLearn!(recent.gameId),
            );
          },
        ),
      ],
    );
  }

  HomeGamesGridEntry _gridEntryFor(
    BuildContext context,
    RecentGameSummary recent,
    Map<String, GameSummary> catalogById,
    ThemeData theme,
  ) {
    final catalogGame = catalogById[recent.gameId];
    final accent = catalogGame != null
        ? colorFromHex(catalogGame.accent)
        : theme.colorScheme.primary;
    final icon = catalogGame != null
        ? getIconFromString(catalogGame.iconCode)
        : Icons.sports_esports_outlined;

    return HomeGamesGridEntry(
      gameId: recent.gameId,
      title: recent.gameName,
      subtitle: context.l10n.homeMatchCount(recent.recentMatchCount),
      icon: icon,
      accent: accent,
      variant: HomeGameCardVariant.recent,
    );
  }
}
