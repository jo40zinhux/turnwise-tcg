import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/l10n/l10n.dart';

/// Confirms abandoning the in-progress match session from the home resume banner.
Future<bool> confirmDismissActiveMatch(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l10n.matchDiscardTitle, style: AppTypography.title(ctx)),
      content: Text(
        ctx.l10n.matchDiscardMessage,
        style: AppTypography.bodyMuted(ctx),
      ),
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.l10n.matchDiscardConfirm),
        ),
      ],
    ),
  );

  return result ?? false;
}
