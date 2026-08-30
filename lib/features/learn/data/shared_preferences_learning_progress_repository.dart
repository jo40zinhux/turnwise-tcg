import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/learning_progress.dart';
import '../domain/learning_progress_repository.dart';

class SharedPreferencesLearningProgressRepository
    implements LearningProgressRepository {
  final SharedPreferences _prefs;

  SharedPreferencesLearningProgressRepository(this._prefs);

  static String _keyFor(String gameId) => 'learn.progress.$gameId';

  @override
  LearningProgress getProgress(String gameId) {
    final raw = _prefs.getString(_keyFor(gameId));
    if (raw == null) return LearningProgress.initial(gameId);
    try {
      return LearningProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return LearningProgress.initial(gameId);
    }
  }

  @override
  Future<void> saveProgress(LearningProgress progress) async {
    await _prefs.setString(
      _keyFor(progress.gameId),
      jsonEncode(progress.toJson()),
    );
  }
}
