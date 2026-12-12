import 'package:flutter/material.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/l10n/l10n.dart';

class HomeDashboardHeader extends StatelessWidget {
  final bool hasActiveSession;
  final String? resumeGameName;

  const HomeDashboardHeader({
    super.key,
    required this.hasActiveSession,
    this.resumeGameName,
  });

  @override
  Widget build(BuildContext context) {
    final showResume = hasActiveSession && resumeGameName != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          showResume
              ? context.l10n.homeHeaderResumeTitle
              : context.l10n.homeHeaderWelcomeTitle,
          style: AppTypography.headline(context),
        ),
        AppSpacing.gapSm,
        Text(
          showResume
              ? context.l10n.homeHeaderResumeSubtitle(resumeGameName!)
              : context.l10n.homeHeaderWelcomeSubtitle,
          style: AppTypography.bodyMuted(context),
        ),
      ],
    );
  }
}
