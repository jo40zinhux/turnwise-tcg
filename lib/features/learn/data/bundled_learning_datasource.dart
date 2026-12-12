import 'package:flutter/services.dart';

class BundledLearningDataSource {
  Future<String> loadRawJson(String gameId) =>
      rootBundle.loadString('assets/learn/$gameId.json');
}
