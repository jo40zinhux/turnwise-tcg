import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../features/auth/providers/auth_providers.dart';
import '../../data/asset_learning_repository.dart';
import '../../data/bundled_learning_datasource.dart';
import '../../data/shared_preferences_learning_progress_repository.dart';
import '../../domain/game_learning_content.dart';
import '../../domain/get_game_learning_content_use_case.dart';
import '../../domain/learning_progress.dart';
import '../../domain/learning_progress_repository.dart';
import '../../domain/learning_repository.dart';
import '../../domain/mark_learning_progress_use_case.dart';
import '../../domain/should_prompt_game_learning_use_case.dart';

final bundledLearningDataSourceProvider =
    Provider<BundledLearningDataSource>((_) => BundledLearningDataSource());

final learningRepositoryProvider = Provider<LearningRepository>((ref) {
  return AssetLearningRepository(
    ref.watch(bundledLearningDataSourceProvider),
  );
});

final learningProgressRepositoryProvider =
    Provider<LearningProgressRepository>((ref) {
  return SharedPreferencesLearningProgressRepository(
    ref.watch(sharedPreferencesProvider),
  );
});

final getGameLearningContentUseCaseProvider =
    Provider<GetGameLearningContentUseCase>((ref) {
  return GetGameLearningContentUseCase(ref.watch(learningRepositoryProvider));
});

final shouldPromptGameLearningUseCaseProvider =
    Provider<ShouldPromptGameLearningUseCase>((ref) {
  return ShouldPromptGameLearningUseCase(
    ref.watch(learningProgressRepositoryProvider),
  );
});

final markLearningProgressUseCaseProvider =
    Provider<MarkLearningProgressUseCase>((ref) {
  return MarkLearningProgressUseCase(
    ref.watch(learningProgressRepositoryProvider),
  );
});

final gameLearningContentProvider =
    FutureProvider.family<GameLearningContent, String>((ref, gameId) {
  return ref.watch(getGameLearningContentUseCaseProvider).call(gameId);
});

class LearningProgressNotifier extends StateNotifier<LearningProgress> {
  final MarkLearningProgressUseCase _useCase;
  final String _gameId;

  LearningProgressNotifier({
    required MarkLearningProgressUseCase useCase,
    required String gameId,
    required LearningProgress initial,
  })  : _useCase = useCase,
        _gameId = gameId,
        super(initial);

  Future<void> markPromptSeen() async {
    await _useCase.markPromptSeen(_gameId);
    state = state.copyWith(promptSeen: true);
  }

  Future<void> markSkippedIntro() async {
    await _useCase.markSkippedIntro(_gameId);
    state = state.copyWith(promptSeen: true, skippedIntro: true);
  }

  Future<void> markCompleted({required int contentVersion}) async {
    await _useCase.markCompleted(_gameId, contentVersion: contentVersion);
    state = state.copyWith(
      promptSeen: true,
      completed: true,
      completedAt: DateTime.now(),
      contentVersionSeen: contentVersion,
    );
  }
}

final learningProgressProvider = StateNotifierProvider.family<
    LearningProgressNotifier, LearningProgress, String>((ref, gameId) {
  final useCase = ref.watch(markLearningProgressUseCaseProvider);
  final repo = ref.watch(learningProgressRepositoryProvider);
  return LearningProgressNotifier(
    useCase: useCase,
    gameId: gameId,
    initial: repo.getProgress(gameId),
  );
});

final shouldPromptLearningProvider =
    Provider.family<bool, String>((ref, gameId) {
  return !ref.watch(learningProgressProvider(gameId)).promptSeen;
});
