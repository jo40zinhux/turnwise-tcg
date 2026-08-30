import 'learning_section.dart';

class GameLearningContent {
  final String gameId;
  final String locale;
  final int version;
  final List<LearningSection> sections;

  const GameLearningContent({
    required this.gameId,
    required this.locale,
    required this.version,
    required this.sections,
  });

  factory GameLearningContent.fromJson(Map<String, dynamic> json) {
    final rawSections = json['sections'] as List<dynamic>? ?? [];
    final sections = rawSections
        .map((e) => LearningSection.fromJson(e as Map<String, dynamic>))
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));

    return GameLearningContent(
      gameId: json['gameId'] as String,
      locale: json['locale'] as String? ?? 'pt',
      version: json['version'] as int? ?? 1,
      sections: sections,
    );
  }
}
