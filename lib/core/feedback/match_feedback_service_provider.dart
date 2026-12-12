import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/presentation/providers/feedback_preferences_providers.dart';
import 'haptics_player.dart';
import 'match_feedback_service.dart';
import 'sound_player.dart';

final hapticsPlayerProvider = Provider<HapticsPlayer>((ref) {
  return const SystemHapticsPlayer();
});

final soundPlayerProvider = Provider<SoundPlayer>((ref) {
  return AssetSoundPlayer();
});

final matchFeedbackServiceProvider = Provider<MatchFeedbackService>((ref) {
  return MatchFeedbackService(
    haptics: ref.watch(hapticsPlayerProvider),
    sounds: ref.watch(soundPlayerProvider),
    preferencesProvider: () => ref.read(feedbackPreferencesProvider),
  );
});
