import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_semantic_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/learning_block.dart';

class LearningBlockView extends StatelessWidget {
  final LearningBlock block;

  const LearningBlockView({super.key, required this.block});

  @override
  Widget build(BuildContext context) {
    final semantic = context.semantic;
    return switch (block.type) {
      LearningBlockType.text => _TextBlock(content: block.content ?? ''),
      LearningBlockType.bulletList =>
        _BulletListBlock(items: block.items ?? []),
      LearningBlockType.warning => _CalloutBlock(
          content: block.content ?? '',
          icon: Icons.warning_amber_rounded,
          color: semantic.warning,
          mutedColor: semantic.warningMuted,
        ),
      LearningBlockType.tip => _CalloutBlock(
          content: block.content ?? '',
          icon: Icons.lightbulb_outline_rounded,
          color: semantic.info,
          mutedColor: semantic.infoMuted,
        ),
    };
  }
}

class _TextBlock extends StatelessWidget {
  final String content;
  const _TextBlock({required this.content});

  @override
  Widget build(BuildContext context) {
    return Text(content, style: AppTypography.body(context));
  }
}

class _BulletListBlock extends StatelessWidget {
  final List<String> items;
  const _BulletListBlock({required this.items});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm + 2),
                Expanded(
                  child: Text(item, style: AppTypography.body(context)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _CalloutBlock extends StatelessWidget {
  final String content;
  final IconData icon;
  final Color color;
  final Color mutedColor;

  const _CalloutBlock({
    required this.content,
    required this.icon,
    required this.color,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: mutedColor,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(icon, color: color, size: 17),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              content,
              style: AppTypography.body(context).copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }
}
