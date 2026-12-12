class LearningProgress {
  final String gameId;
  final bool promptSeen;
  final bool skippedIntro;
  final bool completed;
  final DateTime? completedAt;
  final int? contentVersionSeen;

  const LearningProgress({
    required this.gameId,
    this.promptSeen = false,
    this.skippedIntro = false,
    this.completed = false,
    this.completedAt,
    this.contentVersionSeen,
  });

  factory LearningProgress.initial(String gameId) =>
      LearningProgress(gameId: gameId);

  factory LearningProgress.fromJson(Map<String, dynamic> json) {
    final completedAtMs = json['completedAt'] as int?;
    return LearningProgress(
      gameId: json['gameId'] as String,
      promptSeen: json['promptSeen'] as bool? ?? false,
      skippedIntro: json['skippedIntro'] as bool? ?? false,
      completed: json['completed'] as bool? ?? false,
      completedAt: completedAtMs != null
          ? DateTime.fromMillisecondsSinceEpoch(completedAtMs)
          : null,
      contentVersionSeen: json['contentVersionSeen'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
        'gameId': gameId,
        'promptSeen': promptSeen,
        'skippedIntro': skippedIntro,
        'completed': completed,
        if (completedAt != null)
          'completedAt': completedAt!.millisecondsSinceEpoch,
        if (contentVersionSeen != null)
          'contentVersionSeen': contentVersionSeen,
      };

  LearningProgress copyWith({
    bool? promptSeen,
    bool? skippedIntro,
    bool? completed,
    DateTime? completedAt,
    int? contentVersionSeen,
  }) =>
      LearningProgress(
        gameId: gameId,
        promptSeen: promptSeen ?? this.promptSeen,
        skippedIntro: skippedIntro ?? this.skippedIntro,
        completed: completed ?? this.completed,
        completedAt: completedAt ?? this.completedAt,
        contentVersionSeen: contentVersionSeen ?? this.contentVersionSeen,
      );
}
