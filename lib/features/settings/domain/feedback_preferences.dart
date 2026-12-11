/// User preferences for tactile/audio feedback and match display.
///
/// Persisted via the settings repository; defaults to both enabled so the
/// app feels "alive" out of the box. Sound is treated as opt-out instead of
/// opt-in to match competitive-app expectations.
class FeedbackPreferences {
  final bool hapticEnabled;
  final bool soundEnabled;

  /// Mantém a tela ligada enquanto a tela de partida está aberta.
  final bool keepScreenAwake;

  const FeedbackPreferences({
    required this.hapticEnabled,
    required this.soundEnabled,
    this.keepScreenAwake = true,
  });

  static const FeedbackPreferences defaults = FeedbackPreferences(
    hapticEnabled: true,
    soundEnabled: true,
    keepScreenAwake: true,
  );

  FeedbackPreferences copyWith({
    bool? hapticEnabled,
    bool? soundEnabled,
    bool? keepScreenAwake,
  }) {
    return FeedbackPreferences(
      hapticEnabled: hapticEnabled ?? this.hapticEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FeedbackPreferences &&
          other.hapticEnabled == hapticEnabled &&
          other.soundEnabled == soundEnabled &&
          other.keepScreenAwake == keepScreenAwake;

  @override
  int get hashCode => Object.hash(hapticEnabled, soundEnabled, keepScreenAwake);
}
