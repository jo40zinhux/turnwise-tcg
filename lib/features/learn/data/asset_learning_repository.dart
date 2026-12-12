import 'dart:convert';

import '../domain/game_learning_content.dart';
import '../domain/learning_repository.dart';
import 'bundled_learning_datasource.dart';

class AssetLearningRepository implements LearningRepository {
  final BundledLearningDataSource _datasource;

  AssetLearningRepository(this._datasource);

  @override
  Future<GameLearningContent> getContent(String gameId) async {
    try {
      final raw = await _datasource.loadRawJson(gameId);
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return GameLearningContent.fromJson(json);
    } catch (e) {
      throw Exception('Failed to load learning content for $gameId: $e');
    }
  }
}
