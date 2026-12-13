import 'package:flutter/material.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/learning_section.dart';
import 'learning_block_view.dart';

class LearningSectionCard extends StatefulWidget {
  final LearningSection section;
  final Color accent;
  final bool initiallyExpanded;

  const LearningSectionCard({
    super.key,
    required this.section,
    required this.accent,
    this.initiallyExpanded = false,
  });

  @override
  State<LearningSectionCard> createState() => _LearningSectionCardState();
}

class _LearningSectionCardState extends State<LearningSectionCard>
    with SingleTickerProviderStateMixin {
  late bool _expanded;
  late final AnimationController _controller;
  late final Animation<double> _chevronAngle;
  late final Animation<double> _bodyHeight;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
    _controller = AnimationController(
      duration: const Duration(milliseconds: 220),
      vsync: this,
    );
    _chevronAngle = Tween<double>(begin: 0, end: 0.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _bodyHeight = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    if (_expanded) _controller.value = 1;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    if (_expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accent;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: AppRadius.mdAll,
        border: Border.all(
          color: _expanded
              ? accent.withValues(alpha: 0.45)
              : Colors.white.withValues(alpha: 0.08),
          width: _expanded ? 1.5 : 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.mdAll,
        child: InkWell(
          onTap: _toggle,
          borderRadius: AppRadius.mdAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.md,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.15),
                        borderRadius: AppRadius.smAll,
                        border:
                            Border.all(color: accent.withValues(alpha: 0.3)),
                      ),
                      child: Icon(
                        _iconFor(widget.section.icon),
                        color: accent,
                        size: 18,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        widget.section.title,
                        style: AppTypography.cardTitle(context),
                      ),
                    ),
                    RotationTransition(
                      turns: _chevronAngle,
                      child: Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color:
                            theme.colorScheme.onSurface.withValues(alpha: 0.5),
                        size: 22,
                      ),
                    ),
                  ],
                ),
              ),
              SizeTransition(
                sizeFactor: _bodyHeight,
                axisAlignment: -1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(
                      height: 1,
                      color: theme.colorScheme.outlineVariant
                          .withValues(alpha: 0.3),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = 0;
                              i < widget.section.contentBlocks.length;
                              i++) ...[
                            if (i > 0) const SizedBox(height: AppSpacing.md),
                            LearningBlockView(
                              block: widget.section.contentBlocks[i],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String code) {
    return switch (code) {
      'info_outline' => Icons.info_outline_rounded,
      'emoji_events_outlined' => Icons.emoji_events_outlined,
      'refresh' => Icons.sync_rounded,
      'style' => Icons.style_rounded,
      'lightbulb_outline' => Icons.lightbulb_outline_rounded,
      'warning_amber_rounded' => Icons.warning_amber_rounded,
      'menu_book_outlined' => Icons.menu_book_rounded,
      _ => Icons.circle_outlined,
    };
  }
}
