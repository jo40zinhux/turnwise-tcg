import 'package:flutter_test/flutter_test.dart';
import 'package:turnwise_tcg/features/learn/domain/learning_block.dart';

void main() {
  group('LearningBlockType.fromString', () {
    test('parses text', () {
      expect(LearningBlockType.fromString('text'), LearningBlockType.text);
    });

    test('parses bullet_list', () {
      expect(
        LearningBlockType.fromString('bullet_list'),
        LearningBlockType.bulletList,
      );
    });

    test('parses warning', () {
      expect(
        LearningBlockType.fromString('warning'),
        LearningBlockType.warning,
      );
    });

    test('parses tip', () {
      expect(LearningBlockType.fromString('tip'), LearningBlockType.tip);
    });

    test('unknown defaults to text', () {
      expect(
        LearningBlockType.fromString('unknown_type'),
        LearningBlockType.text,
      );
    });
  });

  group('LearningBlock.fromJson', () {
    test('parses text block', () {
      final block = LearningBlock.fromJson({
        'type': 'text',
        'content': 'Hello world',
      });
      expect(block.type, LearningBlockType.text);
      expect(block.content, 'Hello world');
      expect(block.items, isNull);
    });

    test('parses bullet_list block', () {
      final block = LearningBlock.fromJson({
        'type': 'bullet_list',
        'items': ['Item A', 'Item B'],
      });
      expect(block.type, LearningBlockType.bulletList);
      expect(block.items, ['Item A', 'Item B']);
    });

    test('parses warning block', () {
      final block = LearningBlock.fromJson({
        'type': 'warning',
        'content': 'Be careful!',
      });
      expect(block.type, LearningBlockType.warning);
      expect(block.content, 'Be careful!');
    });

    test('defaults type to text when missing', () {
      final block = LearningBlock.fromJson({'content': 'No type'});
      expect(block.type, LearningBlockType.text);
    });
  });
}
