import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/board_metadata.dart';
import '../../domain/match_board_state.dart';
import '../../domain/match_resources_state.dart';
import 'match_board_panel.dart';
import 'match_resource_bar.dart';

/// Resource bar and board panel section for the match scroll view.
class MatchBoardResourceSliver extends StatelessWidget {
  final String gameId;
  final bool showResourceBar;
  final bool showBoardPanel;
  final MatchResourcesState resources;
  final MatchBoardState board;
  final BoardMetadata boardMetadata;
  final ValueChanged<MatchResourcesState> onResourcesChanged;
  final ValueChanged<MatchBoardState> onBoardChanged;
  final bool canUndoBoard;
  final VoidCallback onUndoBoard;
  final bool boardInitialExpanded;
  final bool showBoardIntroHint;
  final ValueChanged<bool> onBoardExpandedChanged;

  const MatchBoardResourceSliver({
    super.key,
    required this.gameId,
    required this.showResourceBar,
    required this.showBoardPanel,
    required this.resources,
    required this.board,
    required this.boardMetadata,
    required this.onResourcesChanged,
    required this.onBoardChanged,
    required this.canUndoBoard,
    required this.onUndoBoard,
    required this.boardInitialExpanded,
    required this.showBoardIntroHint,
    required this.onBoardExpandedChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (!showResourceBar && !showBoardPanel) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverPadding(
      padding: AppSpacing.screenHorizontal,
      sliver: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppSpacing.gapMd,
            if (showResourceBar)
              MatchResourceBar(
                gameId: gameId,
                resources: resources,
                onChanged: onResourcesChanged,
              ),
            if (showResourceBar && showBoardPanel) AppSpacing.gapSm,
            if (showBoardPanel)
              MatchBoardPanel(
                key: ValueKey('board_$gameId'),
                gameId: gameId,
                boardMetadata: boardMetadata,
                board: board,
                onChanged: onBoardChanged,
                canUndo: canUndoBoard,
                onUndo: onUndoBoard,
                initialExpanded: boardInitialExpanded,
                showIntroHint: showBoardIntroHint,
                onExpandedChanged: onBoardExpandedChanged,
              ),
          ],
        ),
      ),
    );
  }
}
