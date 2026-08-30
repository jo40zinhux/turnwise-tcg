import 'learning_progress_repository.dart';

class ShouldPromptGameLearningUseCase {
  final LearningProgressRepository _repository;

  ShouldPromptGameLearningUseCase(this._repository);

  bool call(String gameId) => !_repository.getProgress(gameId).promptSeen;
}
