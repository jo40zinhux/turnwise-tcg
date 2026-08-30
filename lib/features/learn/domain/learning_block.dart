enum LearningBlockType {
  text,
  bulletList,
  warning,
  tip;

  static LearningBlockType fromString(String raw) {
    switch (raw) {
      case 'bullet_list':
        return LearningBlockType.bulletList;
      case 'warning':
        return LearningBlockType.warning;
      case 'tip':
        return LearningBlockType.tip;
      default:
        return LearningBlockType.text;
    }
  }
}

class LearningBlock {
  final LearningBlockType type;
  final String? content;
  final List<String>? items;

  const LearningBlock({
    required this.type,
    this.content,
    this.items,
  });

  factory LearningBlock.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String? ?? 'text';
    final rawItems = json['items'] as List<dynamic>?;
    return LearningBlock(
      type: LearningBlockType.fromString(rawType),
      content: json['content'] as String?,
      items: rawItems?.map((e) => e as String).toList(),
    );
  }
}
