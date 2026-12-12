import 'package:flutter_test/flutter_test.dart';
import 'package:turnwise_tcg/features/learn/data/asset_learning_repository.dart';
import 'package:turnwise_tcg/features/learn/data/bundled_learning_datasource.dart';

import '../../features/match/support/rules_test_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final repo = AssetLearningRepository(BundledLearningDataSource());

  for (final gameId in kAllGameIds) {
    test('assets/learn/$gameId.json loads and parses correctly', () async {
      final content = await repo.getContent(gameId);

      expect(content.gameId, gameId);
      expect(content.locale, isNotEmpty);
      expect(content.version, greaterThanOrEqualTo(1));
      expect(content.sections, isNotEmpty);

      final ids = content.sections.map((s) => s.id).toSet();
      expect(
        ids,
        containsAll(['intro', 'win_conditions', 'card_types']),
        reason:
            '$gameId must have intro, win_conditions and card_types sections',
      );

      for (final section in content.sections) {
        expect(section.title, isNotEmpty,
            reason: 'Section ${section.id} in $gameId must have a title');
        expect(section.contentBlocks, isNotEmpty,
            reason: 'Section ${section.id} in $gameId must have content');
      }
    });
  }
}
