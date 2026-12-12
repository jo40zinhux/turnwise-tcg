import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnwise_tcg/features/learn/data/shared_preferences_learning_progress_repository.dart';
import 'package:turnwise_tcg/features/learn/domain/learning_progress.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('LearningProgress', () {
    test('initial factory creates default state', () {
      final progress = LearningProgress.initial('pokemon');
      expect(progress.gameId, 'pokemon');
      expect(progress.promptSeen, false);
      expect(progress.skippedIntro, false);
      expect(progress.completed, false);
      expect(progress.completedAt, isNull);
    });

    test('copyWith preserves unchanged fields', () {
      final original = const LearningProgress(gameId: 'magic');
      final updated = original.copyWith(promptSeen: true);
      expect(updated.gameId, 'magic');
      expect(updated.promptSeen, true);
      expect(updated.skippedIntro, false);
    });

    test('round-trips through JSON', () {
      final now = DateTime(2026, 6, 19);
      final original = LearningProgress(
        gameId: 'yugioh',
        promptSeen: true,
        skippedIntro: false,
        completed: true,
        completedAt: now,
        contentVersionSeen: 2,
      );

      final json = original.toJson();
      final restored = LearningProgress.fromJson(json);

      expect(restored.gameId, original.gameId);
      expect(restored.promptSeen, original.promptSeen);
      expect(restored.completed, original.completed);
      expect(
        restored.completedAt?.millisecondsSinceEpoch,
        now.millisecondsSinceEpoch,
      );
      expect(restored.contentVersionSeen, 2);
    });
  });

  group('SharedPreferencesLearningProgressRepository', () {
    test('returns initial progress when no data stored', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);

      final progress = repo.getProgress('pokemon');
      expect(progress.gameId, 'pokemon');
      expect(progress.promptSeen, false);
    });

    test('saves and loads progress for a game', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);

      await repo.saveProgress(
        const LearningProgress(
          gameId: 'magic',
          promptSeen: true,
          skippedIntro: true,
        ),
      );

      final loaded = repo.getProgress('magic');
      expect(loaded.promptSeen, true);
      expect(loaded.skippedIntro, true);
      expect(loaded.completed, false);
    });

    test('stores progress independently per gameId', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);

      await repo.saveProgress(
        const LearningProgress(gameId: 'pokemon', promptSeen: true),
      );
      await repo.saveProgress(
        const LearningProgress(gameId: 'magic', completed: true),
      );

      expect(repo.getProgress('pokemon').promptSeen, true);
      expect(repo.getProgress('pokemon').completed, false);
      expect(repo.getProgress('magic').completed, true);
      expect(repo.getProgress('magic').promptSeen, false);
    });

    test('returns initial progress when stored JSON is corrupt', () async {
      SharedPreferences.setMockInitialValues({
        'learn.progress.yugioh': 'not-valid-json',
      });
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);

      final progress = repo.getProgress('yugioh');
      expect(progress.promptSeen, false);
    });
  });
}
