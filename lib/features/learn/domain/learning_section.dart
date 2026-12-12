import 'learning_block.dart';

class LearningSection {
  final String id;
  final String title;
  final String icon;
  final int order;
  final List<LearningBlock> contentBlocks;

  const LearningSection({
    required this.id,
    required this.title,
    required this.icon,
    required this.order,
    required this.contentBlocks,
  });

  factory LearningSection.fromJson(Map<String, dynamic> json) {
    final rawBlocks = json['contentBlocks'] as List<dynamic>? ?? [];
    return LearningSection(
      id: json['id'] as String,
      title: json['title'] as String,
      icon: json['icon'] as String? ?? 'info_outline',
      order: json['order'] as int? ?? 0,
      contentBlocks: rawBlocks
          .map((e) => LearningBlock.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
