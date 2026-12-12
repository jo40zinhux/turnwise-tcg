import 'package:flutter_test/flutter_test.dart';
import 'package:turnwise_tcg/core/feedback/haptics_player.dart';
import 'package:turnwise_tcg/core/feedback/match_feedback_service.dart';
import 'package:turnwise_tcg/core/feedback/match_sounds.dart';
import 'package:turnwise_tcg/core/feedback/sound_player.dart';
import 'package:turnwise_tcg/features/settings/domain/feedback_preferences.dart';

class _RecordingHapticsPlayer implements HapticsPlayer {
  final List<String> events = [];

  @override
  Future<void> selection() async => events.add('selection');

  @override
  Future<void> light() async => events.add('light');

  @override
  Future<void> medium() async => events.add('medium');

  @override
  Future<void> heavy() async => events.add('heavy');
}

class _RecordingSoundPlayer implements SoundPlayer {
  final List<MatchSound> events = [];

  @override
  Future<void> play(MatchSound sound) async => events.add(sound);
}

void main() {
  group('MatchFeedbackService', () {
    late _RecordingHapticsPlayer haptics;
    late _RecordingSoundPlayer sounds;
    late FeedbackPreferences prefs;
    late MatchFeedbackService service;

    setUp(() {
      haptics = _RecordingHapticsPlayer();
      sounds = _RecordingSoundPlayer();
      prefs = FeedbackPreferences.defaults;
      service = MatchFeedbackService(
        haptics: haptics,
        sounds: sounds,
        preferencesProvider: () => prefs,
      );
    });

    test('actionUsed triggers selection haptic and action tick sound',
        () async {
      await service.actionUsed();
      expect(haptics.events, ['selection']);
      expect(sounds.events, [MatchSound.actionTick]);
    });

    test('actionUnavailable triggers light haptic and unavailable sound',
        () async {
      await service.actionUnavailable();
      expect(haptics.events, ['light']);
      expect(sounds.events, [MatchSound.actionUnavailable]);
    });

    test('actionInvalid triggers heavy haptic and error sound', () async {
      await service.actionInvalid();
      expect(haptics.events, ['heavy']);
      expect(sounds.events, [MatchSound.actionError]);
    });

    test('phaseAdvance triggers selection haptic and phase sound', () async {
      await service.phaseAdvance();
      expect(haptics.events, ['selection']);
      expect(sounds.events, [MatchSound.phaseAdvance]);
    });

    test('turnEnd triggers medium haptic and turn end sound', () async {
      await service.turnEnd();
      expect(haptics.events, ['medium']);
      expect(sounds.events, [MatchSound.turnEnd]);
    });

    test('achievementUnlocked triggers heavy haptic and unlock sound',
        () async {
      await service.achievementUnlocked();
      expect(haptics.events, ['heavy']);
      expect(sounds.events, [MatchSound.achievementUnlock]);
    });

    test('timerWarning triggers light haptic and warning sound', () async {
      await service.timerWarning();
      expect(haptics.events, ['light']);
      expect(sounds.events, [MatchSound.timerWarning]);
    });

    test('timerExpired triggers heavy haptic and expired sound', () async {
      await service.timerExpired();
      expect(haptics.events, ['heavy']);
      expect(sounds.events, [MatchSound.timerExpired]);
    });

    test('all events skip haptics when hapticEnabled is false', () async {
      prefs = const FeedbackPreferences(
        hapticEnabled: false,
        soundEnabled: true,
      );

      await service.actionUsed();
      await service.actionUnavailable();
      await service.actionInvalid();
      await service.phaseAdvance();
      await service.turnEnd();
      await service.achievementUnlocked();
      await service.timerWarning();
      await service.timerExpired();

      expect(haptics.events, isEmpty);
      expect(sounds.events, hasLength(8));
    });

    test('all events skip sounds when soundEnabled is false', () async {
      prefs = const FeedbackPreferences(
        hapticEnabled: true,
        soundEnabled: false,
      );

      await service.actionUsed();
      await service.actionUnavailable();
      await service.actionInvalid();
      await service.phaseAdvance();
      await service.turnEnd();
      await service.achievementUnlocked();
      await service.timerWarning();
      await service.timerExpired();

      expect(haptics.events, hasLength(8));
      expect(sounds.events, isEmpty);
    });

    test('preferences are read lazily on each call', () async {
      await service.actionUsed();
      expect(haptics.events, ['selection']);
      expect(sounds.events, [MatchSound.actionTick]);

      prefs = const FeedbackPreferences(
        hapticEnabled: false,
        soundEnabled: false,
      );
      await service.actionUsed();
      expect(haptics.events, ['selection']);
      expect(sounds.events, [MatchSound.actionTick]);

      prefs = FeedbackPreferences.defaults;
      await service.actionUsed();
      expect(haptics.events, ['selection', 'selection']);
      expect(sounds.events, [MatchSound.actionTick, MatchSound.actionTick]);
    });
  });

  group('MatchSound catalog', () {
    test('each sound maps to a unique bundled asset path', () {
      final paths = MatchSound.values.map((s) => s.assetPath).toSet();
      expect(paths, hasLength(MatchSound.values.length));
      for (final sound in MatchSound.values) {
        expect(sound.assetPath, startsWith('sounds/'));
        expect(sound.assetPath, endsWith('.mp3'));
      }
    });
  });
}
