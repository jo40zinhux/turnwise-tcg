import 'game_learning_content.dart';

abstract class LearningRepository {
  Future<GameLearningContent> getContent(String gameId);
}
