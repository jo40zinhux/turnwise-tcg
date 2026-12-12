import 'learning_progress.dart';

abstract class LearningProgressRepository {
  LearningProgress getProgress(String gameId);
  Future<void> saveProgress(LearningProgress progress);
}
