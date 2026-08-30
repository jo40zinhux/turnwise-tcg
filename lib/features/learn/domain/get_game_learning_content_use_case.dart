import 'game_learning_content.dart';
import 'learning_repository.dart';

class GetGameLearningContentUseCase {
  final LearningRepository _repository;

  GetGameLearningContentUseCase(this._repository);

  Future<GameLearningContent> call(String gameId) =>
      _repository.getContent(gameId);
}
