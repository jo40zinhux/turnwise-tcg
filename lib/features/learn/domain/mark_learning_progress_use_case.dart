import 'learning_progress_repository.dart';

class MarkLearningProgressUseCase {
  final LearningProgressRepository _repository;

  MarkLearningProgressUseCase(this._repository);

  Future<void> markPromptSeen(String gameId) async {
    final current = _repository.getProgress(gameId);
    await _repository.saveProgress(current.copyWith(promptSeen: true));
  }

  Future<void> markSkippedIntro(String gameId) async {
    final current = _repository.getProgress(gameId);
    await _repository.saveProgress(
      current.copyWith(promptSeen: true, skippedIntro: true),
    );
  }

  Future<void> markCompleted(String gameId,
      {required int contentVersion}) async {
    final current = _repository.getProgress(gameId);
    await _repository.saveProgress(
      current.copyWith(
        promptSeen: true,
        completed: true,
        completedAt: DateTime.now(),
        contentVersionSeen: contentVersion,
      ),
    );
  }
}
