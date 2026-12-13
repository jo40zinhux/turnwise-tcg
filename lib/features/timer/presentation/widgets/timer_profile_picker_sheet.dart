import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/timer_profile.dart';
import '../timer_profile_l10n.dart';
import '../../../../core/l10n/l10n.dart';

Future<TimerProfile?> showTimerProfilePickerSheet(BuildContext context) {
  return showModalBottomSheet<TimerProfile>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => const _TimerProfilePickerSheet(),
  );
}

class _TimerProfilePickerSheet extends StatelessWidget {
  const _TimerProfilePickerSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: AppSpacing.screen,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.l10n.timerPickerTitle,
              style: AppTypography.headline(context),
            ),
            AppSpacing.gapSm,
            Text(
              context.l10n.timerPickerHint,
              style: AppTypography.bodyMuted(context),
            ),
            AppSpacing.gapLg,
            ...TimerProfile.values.map((profile) {
              return Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.mdAll,
                    side: BorderSide(
                      color: Theme.of(context)
                          .colorScheme
                          .outlineVariant
                          .withValues(alpha: 0.4),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: AppRadius.mdAll,
                    onTap: () => Navigator.pop(context, profile),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.title(context.l10n),
                                  style: AppTypography.cardTitle(context),
                                ),
                                AppSpacing.gapXs,
                                Text(
                                  profile.description(context.l10n),
                                  style: AppTypography.caption(context),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
