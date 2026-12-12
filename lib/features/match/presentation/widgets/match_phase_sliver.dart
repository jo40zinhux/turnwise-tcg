import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/phase_tile.dart';
import '../../domain/turn_phase.dart';

/// Phase toggle + [PhaseTile] list inside a match [CustomScrollView].
class MatchPhaseSliver extends StatelessWidget {
  final List<TurnPhase> phases;
  final int currentPhaseIndex;
  final bool showAllPhases;
  final Map<int, GlobalKey> phaseTileKeys;
  final ValueChanged<bool> onShowAllPhasesChanged;
  final VoidCallback onPhaseViewModeChanged;

  const MatchPhaseSliver({
    super.key,
    required this.phases,
    required this.currentPhaseIndex,
    required this.showAllPhases,
    required this.phaseTileKeys,
    required this.onShowAllPhasesChanged,
    required this.onPhaseViewModeChanged,
  });

  GlobalKey _phaseKey(int index) =>
      phaseTileKeys.putIfAbsent(index, GlobalKey.new);

  @override
  Widget build(BuildContext context) {
    final visiblePhaseIndices = showAllPhases
        ? List.generate(phases.length, (i) => i)
        : [currentPhaseIndex.clamp(0, phases.length - 1)];

    return SliverMainAxisGroup(
      slivers: [
        if (phases.length > 1)
          SliverPadding(
            padding: AppSpacing.screenHorizontal,
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: showAllPhases
                      ? TextButton.icon(
                          onPressed: () {
                            onShowAllPhasesChanged(false);
                            onPhaseViewModeChanged();
                          },
                          icon: const Icon(Icons.unfold_less_rounded, size: 18),
                          label: Text(context.l10n.phasesShowCurrentOnly),
                        )
                      : TextButton.icon(
                          onPressed: () {
                            onShowAllPhasesChanged(true);
                            onPhaseViewModeChanged();
                          },
                          icon: const Icon(Icons.unfold_more_rounded, size: 18),
                          label:
                              Text(context.l10n.phasesShowAll(phases.length)),
                        ),
                ),
              ),
            ),
          ),
        SliverPadding(
          padding: AppSpacing.screenHorizontal,
          sliver: SliverList.separated(
            itemCount: visiblePhaseIndices.length,
            separatorBuilder: (context, index) => AppSpacing.gapMd,
            itemBuilder: (context, listIndex) {
              final index = visiblePhaseIndices[listIndex];
              final phase = phases[index];
              return PhaseTile(
                key: _phaseKey(index),
                phase: phase,
                isCurrent: currentPhaseIndex == index,
                isPast: currentPhaseIndex > index,
              );
            },
          ),
        ),
      ],
    );
  }
}
