import 'package:audioplayers/audioplayers.dart';

import 'match_sounds.dart';

/// Thin abstraction over audio playback so [MatchFeedbackService] stays testable.
abstract class SoundPlayer {
  Future<void> play(MatchSound sound);
}

/// Plays bundled SFX from [MatchSound.assetPath] via [audioplayers].
class AssetSoundPlayer implements SoundPlayer {
  static const _volume = 0.55;

  final AudioPlayer _player;

  AssetSoundPlayer({AudioPlayer? player})
      : _player = player ?? AudioPlayer(playerId: 'match_feedback');

  @override
  Future<void> play(MatchSound sound) async {
    try {
      await _player.setPlayerMode(PlayerMode.lowLatency);
      await _player.setVolume(_volume);
      await _player.stop();
      await _player.play(AssetSource(sound.assetPath));
    } catch (_) {
      // Best-effort feedback — missing/corrupt assets must not break match flow.
    }
  }
}

/// No-op implementation for tests and reduced-motion contexts.
class SilentSoundPlayer implements SoundPlayer {
  const SilentSoundPlayer();

  @override
  Future<void> play(MatchSound sound) async {}
}
