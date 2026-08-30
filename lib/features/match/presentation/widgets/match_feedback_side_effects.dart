import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/feedback/match_feedback_service_provider.dart';
import '../../domain/match_feedback.dart';
import '../providers/match_providers.dart';
import '../utils/match_feedback_snackbar.dart';

/// Side-effects driven by [matchStateProvider]: snackbars, feedback, scroll, coaches.
class MatchFeedbackSideEffects extends ConsumerStatefulWidget {
  final String gameId;
  final ScrollController scrollController;
  final Map<int, GlobalKey> phaseTileKeys;
  final VoidCallback onUndoCoachReset;
  final Widget child;

  const MatchFeedbackSideEffects({
    super.key,
    required this.gameId,
    required this.scrollController,
    required this.phaseTileKeys,
    required this.onUndoCoachReset,
    required this.child,
  });

  @override
  ConsumerState<MatchFeedbackSideEffects> createState() =>
      MatchFeedbackSideEffectsState();
}

class MatchFeedbackSideEffectsState
    extends ConsumerState<MatchFeedbackSideEffects> {
  int? _lastScrolledPhaseIndex;

  void resetPhaseScrollTracking() {
    _lastScrolledPhaseIndex = null;
  }

  int _totalActionUsage(Map<String, int> usage) {
    return usage.values.fold(0, (sum, count) => sum + count);
  }

  void _scrollToCurrentPhase(int phaseIndex) {
    if (_lastScrolledPhaseIndex == phaseIndex) return;
    _lastScrolledPhaseIndex = phaseIndex;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;

      final phaseContext = widget.phaseTileKeys[phaseIndex]?.currentContext;
      if (phaseContext != null) {
        await Scrollable.ensureVisible(
          phaseContext,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOut,
          alignment: 0.05,
        );
        return;
      }

      if (widget.scrollController.hasClients) {
        await widget.scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final feedbackService = ref.read(matchFeedbackServiceProvider);
    final notifier = ref.read(matchStateProvider(widget.gameId).notifier);

    ref.listen(matchStateProvider(widget.gameId), (previous, next) {
      final feedback = next.feedback;
      if (feedback != null && feedback != previous?.feedback) {
        switch (feedback.type) {
          case MatchFeedbackType.success:
            feedbackService.actionUsed();
          case MatchFeedbackType.error:
            feedbackService.actionInvalid();
          case MatchFeedbackType.info:
            feedbackService.actionUsed();
        }
        showMatchFeedbackSnackBar(context, feedback);
        notifier.clearFeedback();
      }

      final prevTotal =
          _totalActionUsage(previous?.actionUsageCount ?? const {});
      final nextTotal = _totalActionUsage(next.actionUsageCount);
      if (nextTotal > prevTotal) {
        widget.onUndoCoachReset();
      }
      if (nextTotal == 0) {
        widget.onUndoCoachReset();
      }

      if (previous?.currentPhaseIndex != next.currentPhaseIndex) {
        _scrollToCurrentPhase(next.currentPhaseIndex);
      }
    });

    return widget.child;
  }
}
