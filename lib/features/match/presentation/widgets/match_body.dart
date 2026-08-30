import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/match_feedback_service_provider.dart';
import '../../../../core/observability/app_analytics_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/list_screen_skeleton.dart';
import '../../../../shared/widgets/skeleton_box.dart';
import '../../../timer/presentation/providers/match_timer_providers.dart';
import '../../domain/action_enforcement.dart';
import '../../domain/game_rules.dart';
import '../../domain/game_rules_metadata.dart';
import '../../domain/match_action_filter.dart';
import '../../domain/match_coach_tips.dart';
import '../providers/match_board_panel_preferences_provider.dart';
import '../providers/match_providers.dart';
import 'match_board_resource_sliver.dart';
import 'match_body_header.dart';
import 'match_body_phase_button.dart';
import 'match_body_play_area.dart';
import 'match_feedback_side_effects.dart';
import 'match_phase_sliver.dart';
import 'match_target_picker_sheet.dart';

/// Scrollable match play area: phases, effects, actions, phase advance CTA.
class MatchBody extends ConsumerStatefulWidget {
  final String gameId;
  final GameRules rules;
  final VoidCallback onRequestSetup;

  const MatchBody({
    super.key,
    required this.gameId,
    required this.rules,
    required this.onRequestSetup,
  });

  @override
  ConsumerState<MatchBody> createState() => _MatchBodyState();
}

class _MatchBodyState extends ConsumerState<MatchBody> {
  final _scrollController = ScrollController();
  final _phaseTileKeys = <int, GlobalKey>{};
  final _sideEffectsKey = GlobalKey<MatchFeedbackSideEffectsState>();
  bool _showAllPhases = false;
  bool _undoCoachDismissed = false;
  bool _trackerNoticeDismissed = false;
  final Set<String> _dismissedCoachTipIds = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(matchStateProvider(widget.gameId).notifier)
          .reconcilePhaseIndex(widget.rules.phases.length);
      widget.onRequestSetup();
    });
  }

  @override
  void didUpdateWidget(MatchBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.gameId != widget.gameId) {
      _phaseTileKeys.clear();
      _sideEffectsKey.currentState?.resetPhaseScrollTracking();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleActionPressed(String actionId) async {
    final action =
        widget.rules.actions.firstWhere((a) => a.id == actionId);
    final matchState = ref.read(matchStateProvider(widget.gameId));

    if (!ActionEnforcement.shouldPromptForTarget(
          rules: widget.rules,
          action: action,
          state: matchState.engineState,
        )) {
      ref.read(matchStateProvider(widget.gameId).notifier).attemptAction(
            actionId,
          );
      return;
    }

    final selection = await showMatchTargetPickerSheet(
      context,
      gameId: widget.gameId,
      boardMetadata: widget.rules.metadata.board,
      action: action,
      board: matchState.effectsState.board,
    );
    if (selection == null || !mounted) return;

    ref.read(matchStateProvider(widget.gameId).notifier).attemptAction(
          actionId,
          targetId: selection.targetId,
          board: selection.board,
        );
  }

  void _resetPhaseScrollTracking() {
    _sideEffectsKey.currentState?.resetPhaseScrollTracking();
  }

  @override
  Widget build(BuildContext context) {
    final matchState = ref.watch(matchStateProvider(widget.gameId));
    final isOpponentTurn = ref.watch(
      matchStateProvider(widget.gameId)
          .select((s) => s.effectsState.isOpponentTurn),
    );
    final notifier = ref.read(matchStateProvider(widget.gameId).notifier);
    final engine = ref.read(matchEngineProvider);
    final feedbackService = ref.read(matchFeedbackServiceProvider);

    final actionUsageTotal = matchState.actionUsageCount.values
        .fold(0, (sum, count) => sum + count);
    final showActionUndoCoach =
        actionUsageTotal > 0 && !_undoCoachDismissed;

    final timerState = ref.watch(matchTimerProvider(widget.gameId));

    if (timerState == null) {
      return const Padding(
        padding: AppSpacing.screen,
        child: Column(
          children: [
            SkeletonBox(height: 56),
            AppSpacing.gapMd,
            Expanded(child: ListScreenSkeleton(itemCount: 4)),
          ],
        ),
      );
    }

    final phases = widget.rules.phases;
    final currentPhaseIndex =
        matchState.currentPhaseIndex.clamp(0, phases.length - 1);
    final currentPhaseId = phases[currentPhaseIndex].id;
    final isLastPhase = matchState.currentPhaseIndex == phases.length - 1;
    final phaseActions = MatchActionFilter.forMatchContext(
      actions: widget.rules.actions,
      phaseId: currentPhaseId,
      isOpponentTurn: isOpponentTurn,
    );
    final contextualCoachTip = MatchCoachTips.activeTip(
      rules: widget.rules,
      state: matchState.engineState,
      dismissedTipIds: _dismissedCoachTipIds,
    );

    final showResourceBar =
        GameRulesMetadata.showResourceBarFor(widget.gameId);
    final board = matchState.effectsState.board;
    final showBoardPanel = board.targets.isNotEmpty;
    final boardPrefs = ref.watch(matchBoardPanelPreferencesProvider);

    return MatchFeedbackSideEffects(
      key: _sideEffectsKey,
      gameId: widget.gameId,
      scrollController: _scrollController,
      phaseTileKeys: _phaseTileKeys,
      onUndoCoachReset: () {
        if (!_undoCoachDismissed) return;
        setState(() => _undoCoachDismissed = false);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MatchBodyHeader(
            gameId: widget.gameId,
            currentPhaseIndex: currentPhaseIndex,
            totalPhases: phases.length,
            turnNumber: matchState.effectsState.turnNumber,
            playerWentFirst: matchState.effectsState.playerWentFirst,
            isOpponentTurn: isOpponentTurn,
            onPlayerWentFirst: notifier.setPlayerWentFirst,
            onCompleteOpponentTurn: isOpponentTurn
                ? notifier.completeOpponentTurn
                : null,
            lifeTracker: widget.rules.metadata.lifeTracker,
            effectsState: matchState.effectsState,
            onLifeAdjust: ({
              required counterId,
              required isPlayer,
              required delta,
              required counter,
            }) =>
                notifier.adjustLife(
              counterId: counterId,
              isPlayer: isPlayer,
              delta: delta,
              counter: counter,
            ),
          ),
          Expanded(
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                MatchPhaseSliver(
                  phases: phases,
                  currentPhaseIndex: currentPhaseIndex,
                  showAllPhases: _showAllPhases,
                  phaseTileKeys: _phaseTileKeys,
                  onShowAllPhasesChanged: (value) =>
                      setState(() => _showAllPhases = value),
                  onPhaseViewModeChanged: _resetPhaseScrollTracking,
                ),
                MatchBoardResourceSliver(
                  gameId: widget.gameId,
                  showResourceBar: showResourceBar,
                  showBoardPanel: showBoardPanel,
                  resources: matchState.effectsState.resources,
                  board: board,
                  boardMetadata: widget.rules.metadata.board,
                  onResourcesChanged: notifier.updateResources,
                  onBoardChanged: notifier.updateBoard,
                  canUndoBoard: notifier.hasManualBoardUndo,
                  onUndoBoard: notifier.revertLastBoardEdit,
                  boardInitialExpanded:
                      boardPrefs.isExpanded(widget.gameId) ||
                          !boardPrefs.introSeen,
                  showBoardIntroHint: !boardPrefs.introSeen,
                  onBoardExpandedChanged: (expanded) async {
                    await boardPrefs.setExpanded(widget.gameId, expanded);
                    if (expanded) {
                      await boardPrefs.markIntroSeen();
                    }
                  },
                ),
                SliverPadding(
                  padding: AppSpacing.screenHorizontal,
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppSpacing.gapLg,
                        const Divider(),
                        AppSpacing.gapMd,
                        MatchBodyPlayArea(
                          rules: widget.rules,
                          engineState: matchState.engineState,
                          phaseActions: phaseActions,
                          actionUsageCount: matchState.actionUsageCount,
                          maxUsageForAction: (action) =>
                              engine.maxUsagePerTurn(widget.rules, action),
                          isActionLocked: notifier.isActionLocked,
                          onActionPressed: _handleActionPressed,
                          onActionRevert: notifier.revertAction,
                          onActionUnavailable:
                              feedbackService.actionUnavailable,
                          onApplyEffect: notifier.applyEffect,
                          onRemoveEffect: notifier.removeActiveEffect,
                          onDismissCheckup: notifier.dismissCheckup,
                          showTrackerNotice: !_trackerNoticeDismissed,
                          onDismissTrackerNotice: () => setState(
                            () => _trackerNoticeDismissed = true,
                          ),
                          contextualCoachTip: contextualCoachTip,
                          onDismissContextualCoachTip: () {
                            if (contextualCoachTip == null) return;
                            setState(() {
                              _dismissedCoachTipIds.add(contextualCoachTip.id);
                            });
                            ref.read(appAnalyticsProvider).logCoachTipDismissed(
                                  tipId: contextualCoachTip.id,
                                );
                          },
                          showActionUndoCoach: showActionUndoCoach,
                          onDismissActionUndoCoach: () {
                            setState(() => _undoCoachDismissed = true);
                            ref.read(appAnalyticsProvider).logCoachTipDismissed(
                                  tipId: 'match_action_undo',
                                );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          MatchBodyPhaseButton(
            isLastPhase: isLastPhase,
            isOpponentTurn: isOpponentTurn,
            onPressed: () {
              if (isLastPhase) {
                feedbackService.turnEnd();
              } else {
                feedbackService.phaseAdvance();
              }
              notifier.nextPhase();
            },
          ),
        ],
      ),
    );
  }
}
