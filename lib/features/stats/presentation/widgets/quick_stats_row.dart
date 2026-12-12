import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/duration_format.dart';
import '../../domain/match_stats.dart';
import 'stat_metric_card.dart';
import '../../../../core/l10n/l10n.dart';

class QuickStatsRow extends StatelessWidget {
  final MatchStats stats;
  final VoidCallback? onTap;

  const QuickStatsRow({
    super.key,
    required this.stats,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final winRateLabel = stats.winRatePercent != null
        ? '${stats.winRatePercent!.toStringAsFixed(0)}%'
        : context.l10n.commonEmptyValue;
    final avgDurationLabel = stats.averageDuration != null
        ? DurationFormat.short(stats.averageDuration!)
        : context.l10n.commonEmptyValue;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(context.l10n.statsYourStats,
                style: AppTypography.label(context)),
            const Spacer(),
            if (onTap != null)
              TextButton(
                onPressed: onTap,
                child: Text(context.l10n.commonSeeEverything),
              ),
          ],
        ),
        AppSpacing.gapSm,
        Row(
          children: [
            StatMetricCard(
              label: context.l10n.statsThisWeek,
              value: '${stats.matchesThisWeek}',
              icon: Icons.calendar_today_rounded,
            ),
            AppSpacing.gapMd,
            StatMetricCard(
              label: context.l10n.statsWinrate,
              value: winRateLabel,
              icon: Icons.emoji_events_outlined,
            ),
            AppSpacing.gapMd,
            StatMetricCard(
              label: context.l10n.statsAverageTime,
              value: avgDurationLabel,
              icon: Icons.timer_outlined,
            ),
          ],
        ),
      ],
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.mdAll,
        child: content,
      ),
    );
  }
}
