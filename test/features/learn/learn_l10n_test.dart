import 'package:flutter_test/flutter_test.dart';

import '../../support/l10n_test_helpers.dart';

void main() {
  group('textos do Learn', () {
    test('resumo de tópicos usa singular e plural', () {
      expect(testL10n.learnTopicsSummary(1), '1 tópico · leitura rápida');
      expect(testL10n.learnTopicsSummary(5), '5 tópicos · leitura rápida');
    });

    test('pergunta do prompt inclui o nome do jogo', () {
      expect(testL10n.learnPromptQuestionLead, 'Você já sabe jogar');
      expect(testL10n.learnPromptQuestionGame('Meu Jogo'), 'Meu Jogo?');
    });

    test('botões e títulos', () {
      expect(testL10n.learnPromptTeachMe, 'Não, me ensine!');
      expect(testL10n.learnPromptAlreadyKnow, 'Sim, já sei jogar');
      expect(testL10n.learnBasicRules, 'Regras Básicas');
      expect(testL10n.learnStartMatch, 'Começar partida');
      expect(testL10n.commonClose, 'Fechar');
    });
  });
}
