import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnwise_tcg/features/learn/data/shared_preferences_learning_progress_repository.dart';
import 'package:turnwise_tcg/features/learn/domain/learning_progress.dart';
import 'package:turnwise_tcg/features/learn/domain/should_prompt_game_learning_use_case.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('ShouldPromptGameLearningUseCase', () {
    test('returns true when prompt has never been seen', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);
      final useCase = ShouldPromptGameLearningUseCase(repo);

      expect(useCase.call('pokemon'), isTrue);
    });

    test('returns false after prompt has been seen', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);
      final useCase = ShouldPromptGameLearningUseCase(repo);

      await repo.saveProgress(
        const LearningProgress(gameId: 'pokemon', promptSeen: true),
      );

      expect(useCase.call('pokemon'), isFalse);
    });

    test('returns false even when completed = false if prompt was shown',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);
      final useCase = ShouldPromptGameLearningUseCase(repo);

      await repo.saveProgress(
        const LearningProgress(
          gameId: 'magic',
          promptSeen: true,
          skippedIntro: true,
          completed: false,
        ),
      );

      expect(useCase.call('magic'), isFalse);
    });

    test('game ids are independent', () async {
      final prefs = await SharedPreferences.getInstance();
      final repo = SharedPreferencesLearningProgressRepository(prefs);
      final useCase = ShouldPromptGameLearningUseCase(repo);

      await repo.saveProgress(
        const LearningProgress(gameId: 'pokemon', promptSeen: true),
      );

      expect(useCase.call('pokemon'), isFalse);
      expect(useCase.call('magic'), isTrue);
    });
  });
}
