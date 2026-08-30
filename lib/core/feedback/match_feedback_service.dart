import 'haptics_player.dart';
import 'match_sounds.dart';
import 'sound_player.dart';
import '../../features/settings/domain/feedback_preferences.dart';

/// Centralised haptic and audio feedback for match events.
///
/// Respects [FeedbackPreferences] so users can disable either channel globally
/// without touching call sites.
class MatchFeedbackService {
  final HapticsPlayer _haptics;
  final SoundPlayer _sounds;
  final FeedbackPreferences Function() _preferences;

  const MatchFeedbackService({
    required HapticsPlayer haptics,
    required SoundPlayer sounds,
    required FeedbackPreferences Function() preferencesProvider,
  })  : _haptics = haptics,
        _sounds = sounds,
        _preferences = preferencesProvider;

  bool get _hapticOn => _preferences().hapticEnabled;
  bool get _soundOn => _preferences().soundEnabled;

  /// Selection-tick: ação válida usada.
  Future<void> actionUsed() async {
    await Future.wait([
      if (_hapticOn) _haptics.selection(),
      if (_soundOn) _sounds.play(MatchSound.actionTick),
    ]);
  }

  /// Light impact + sem snackbar: ação esgotada/indisponível.
  Future<void> actionUnavailable() async {
    await Future.wait([
      if (_hapticOn) _haptics.light(),
      if (_soundOn) _sounds.play(MatchSound.actionUnavailable),
    ]);
  }

  /// Heavy impact: erro de regra ("fase errada", "limite atingido").
  Future<void> actionInvalid() async {
    await Future.wait([
      if (_hapticOn) _haptics.heavy(),
      if (_soundOn) _sounds.play(MatchSound.actionError),
    ]);
  }

  /// Selection-tick: avanço de fase.
  Future<void> phaseAdvance() async {
    await Future.wait([
      if (_hapticOn) _haptics.selection(),
      if (_soundOn) _sounds.play(MatchSound.phaseAdvance),
    ]);
  }

  /// Medium impact: fim de turno completo.
  Future<void> turnEnd() async {
    await Future.wait([
      if (_hapticOn) _haptics.medium(),
      if (_soundOn) _sounds.play(MatchSound.turnEnd),
    ]);
  }

  /// Heavy impact: conquista desbloqueada (celebração).
  Future<void> achievementUnlocked() async {
    await Future.wait([
      if (_hapticOn) _haptics.heavy(),
      if (_soundOn) _sounds.play(MatchSound.achievementUnlock),
    ]);
  }

  /// Light impact: timer entrou em aviso (≤5 min).
  Future<void> timerWarning() async {
    await Future.wait([
      if (_hapticOn) _haptics.light(),
      if (_soundOn) _sounds.play(MatchSound.timerWarning),
    ]);
  }

  /// Heavy impact: timer expirou.
  Future<void> timerExpired() async {
    await Future.wait([
      if (_hapticOn) _haptics.heavy(),
      if (_soundOn) _sounds.play(MatchSound.timerExpired),
    ]);
  }
}
