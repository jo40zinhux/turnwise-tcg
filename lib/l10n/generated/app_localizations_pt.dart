// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'TurnWise';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonContinue => 'Continuar';

  @override
  String get commonGotIt => 'Entendi';

  @override
  String get commonRetry => 'Tentar novamente';

  @override
  String get commonSeeAll => 'Ver todos';

  @override
  String get commonSeeEverything => 'Ver tudo';

  @override
  String get commonYou => 'Você';

  @override
  String get commonOpponent => 'Oponente';

  @override
  String get commonUndo => 'Desfazer';

  @override
  String get commonEmptyValue => '—';

  @override
  String get commonLoadDataError => 'Não foi possível carregar os dados.';

  @override
  String get commonPlay => 'Jogar';

  @override
  String get commonClose => 'Fechar';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navAchievements => 'Conquistas';

  @override
  String get navStats => 'Estatísticas';

  @override
  String get navSettings => 'Configurações';

  @override
  String get authWelcomeTitle => 'Bem-vindo ao\nTurnWise';

  @override
  String get authTagline => 'Assistente de turno para mesas presenciais.';

  @override
  String get authPlayAsGuest => 'Jogar sem conta';

  @override
  String get authOfflineHint => 'Funciona offline depois do primeiro acesso.';

  @override
  String get authContinueWithGoogle => 'Continuar com Google';

  @override
  String get authContinueWithApple => 'Continuar com Apple';

  @override
  String get authErrorGeneric => 'Não foi possível entrar. Tente novamente.';

  @override
  String get authErrorGuest =>
      'Não foi possível entrar sem conta. Verifique sua conexão e tente novamente.';

  @override
  String get authErrorGoogleToken =>
      'Não foi possível validar a conta Google. Tente novamente.';

  @override
  String get authErrorGoogle =>
      'Falha ao entrar com Google. Verifique sua internet e tente novamente.';

  @override
  String get authErrorApple => 'Não foi possível entrar com Apple.';

  @override
  String get authErrorAppleConnection =>
      'Falha ao entrar com Apple. Verifique sua conexão e tente novamente.';

  @override
  String get authErrorAppleCredential =>
      'Não foi possível obter a credencial Apple. Tente novamente.';

  @override
  String get authErrorNetwork =>
      'Sem conexão com a internet. Tente novamente ou use \"Jogar sem conta\".';

  @override
  String get authErrorTooManyRequests =>
      'Muitas tentativas. Aguarde um momento e tente de novo.';

  @override
  String get authErrorInvalidCredential =>
      'Credencial inválida ou conta desativada. Tente outro método de acesso.';

  @override
  String get authErrorAccountExists =>
      'Já existe uma conta com este e-mail. Entre com o método original.';

  @override
  String get authErrorCredentialInUse =>
      'Esta conta já está vinculada a outro usuário.';

  @override
  String get authErrorOperationNotAllowed =>
      'Este método de acesso não está ativo. Fale com o suporte.';

  @override
  String get authErrorCancelled => 'Acesso cancelado.';

  @override
  String authErrorUnknown(String code) {
    return 'Não foi possível entrar ($code). Tente novamente.';
  }

  @override
  String get onboardingHeadline1 => 'Jogue com confiança.';

  @override
  String get onboardingHeadline2 => 'Nunca perca uma ação importante.';

  @override
  String get onboardingHeadline3 => 'Evolua a cada partida.';

  @override
  String get onboardingPage1 =>
      'TurnWise é seu assistente inteligente para partidas presenciais de TCG.';

  @override
  String get onboardingPage2 =>
      'Checklist de turno, controle de prêmios e lembretes inteligentes durante a partida.';

  @override
  String get onboardingPage3 =>
      'Histórico, estatísticas e conquistas para acompanhar sua jornada.';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingStart => 'Começar';

  @override
  String get onboardingNext => 'Próximo';

  @override
  String get homeLoadGamesError => 'Não foi possível carregar os jogos.';

  @override
  String get homeNoGamesTitle => 'Nenhum jogo disponível';

  @override
  String get homeNoGamesMessage =>
      'Ainda não temos TCGs configurados. Volte em breve.';

  @override
  String get homeAllGames => 'Todos os jogos';

  @override
  String homeAllGamesCount(int count) {
    return 'Todos os jogos ($count)';
  }

  @override
  String get homePlayGame => 'Jogar!';

  @override
  String get homeCarouselHint =>
      'Deslize para ver mais jogos ou toque em Ver todos para a lista completa.';

  @override
  String get homeRecentGames => 'Jogos recentes';

  @override
  String homeRecentGamesCount(int count) {
    return 'Jogos recentes ($count)';
  }

  @override
  String homeMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count partidas',
      one: '1 partida',
    );
    return '$_temp0';
  }

  @override
  String get homeHeaderResumeTitle => 'Continue sua partida';

  @override
  String get homeHeaderWelcomeTitle => 'Bem-vindo ao TurnWise';

  @override
  String homeHeaderResumeSubtitle(String gameName) {
    return 'Retome $gameName ou explore seu painel.';
  }

  @override
  String get homeHeaderWelcomeSubtitle =>
      'Seu painel de TCG: estatísticas, atalhos e jogos em um só lugar.';

  @override
  String get homeExplore => 'Explorar';

  @override
  String get homeSummary => 'Resumo';

  @override
  String get homePickGameOrLearn =>
      'Toque para jogar · mantenha pressionado para ver as regras básicas.';

  @override
  String get homePickGame => 'Escolha um jogo para começar uma partida.';

  @override
  String get matchLoading => 'Carregando...';

  @override
  String get matchLoadError => 'Não foi possível carregar';

  @override
  String get matchOptionsTooltip => 'Opções da partida';

  @override
  String get matchWhoGoesFirst => 'Quem joga primeiro';

  @override
  String get matchEnd => 'Encerrar partida';

  @override
  String get matchRulesLoadError =>
      'Não foi possível carregar as regras deste jogo.';

  @override
  String get matchBackToHome => 'Voltar ao início';

  @override
  String get matchDiscardTitle => 'Descartar partida?';

  @override
  String get matchDiscardMessage =>
      'O progresso deste turno será perdido. Esta ação não pode ser desfeita.';

  @override
  String get matchDiscardConfirm => 'Descartar';

  @override
  String get matchCompleteQuestion => 'Como terminou a partida?';

  @override
  String get matchNotesOptional => 'Observações (opcional)';

  @override
  String get matchSaveAndEnd => 'Salvar e encerrar';

  @override
  String get matchReminderConfirm =>
      'Confirme esta regra no tabuleiro físico antes de continuar.';

  @override
  String boardNoFlags(String slots) {
    return '$slots · nenhum estado marcado';
  }

  @override
  String boardActiveFlags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count estados ativos',
      one: '1 estado ativo',
    );
    return '$_temp0';
  }

  @override
  String boardTargetRemoved(String label) {
    return '$label removido';
  }

  @override
  String get boardCollapse => 'Recolher tabuleiro';

  @override
  String get boardExpand => 'Expandir tabuleiro';

  @override
  String get boardExpanded => 'Tabuleiro expandido';

  @override
  String boardCollapsed(String summary) {
    return 'Tabuleiro recolhido. $summary';
  }

  @override
  String get boardTitle => 'Tabuleiro';

  @override
  String get boardUndoLast => 'Desfazer última alteração';

  @override
  String get boardUndoLastSemantics => 'Desfazer última alteração no tabuleiro';

  @override
  String get boardHint =>
      'Marque aqui o que está no tabuleiro físico. Toque para expandir.';

  @override
  String get boardAddTarget => 'Adicionar alvo';

  @override
  String boardRemoveTarget(String label) {
    return 'Remover $label';
  }

  @override
  String get boardFlagTapToUnmark => 'Toque para desmarcar';

  @override
  String get boardFlagTapToMark => 'Toque para marcar';

  @override
  String boardFlagMarked(String label) {
    return '$label, marcado';
  }

  @override
  String phasesShowAll(int count) {
    return 'Ver todas as fases ($count)';
  }

  @override
  String get phasesShowCurrentOnly => 'Mostrar só a fase atual';

  @override
  String get phaseWaitOpponent => 'Aguarde o turno do oponente';

  @override
  String get phaseEndTurn => 'Terminar turno';

  @override
  String get phaseNext => 'Próxima fase';

  @override
  String get phaseOpponentHint =>
      'Use \"Oponente terminou\" acima quando o oponente acabar o turno.';

  @override
  String phaseProgress(int current, int total) {
    return 'Fase $current de $total';
  }

  @override
  String get actionsTitle => 'Ações';

  @override
  String get actionsUndoHint =>
      'Tocou sem querer? Toque de novo (ou mantenha pressionado) para desfazer.';

  @override
  String get actionsNoneInPhase =>
      'Nenhuma ação nesta fase. Avance para a próxima.';

  @override
  String get actionChipTapToUndo => 'Toque para desfazer';

  @override
  String get actionChipHoldToUndo => 'Mantenha pressionado para desfazer';

  @override
  String get actionChipHoldForRule => 'Mantenha pressionado para ver a regra';

  @override
  String get actionChipExhausted => 'Limite atingido neste turno';

  @override
  String get actionChipRecord =>
      'Registra a ação e confirma a regra no tabuleiro';

  @override
  String get checkupMarkDone => 'Marcar como feito';

  @override
  String get effectsTitle => 'Estado da mesa';

  @override
  String get effectsMark => 'Marcar efeito';

  @override
  String get effectsEmpty =>
      'Sem efeitos ativos. Use \"Marcar efeito\" para condições entre turnos.';

  @override
  String effectsDurationTurns(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count turnos',
      one: '1 turno',
    );
    return '$_temp0';
  }

  @override
  String effectsDurationPhases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fases',
      one: '1 fase',
    );
    return '$_temp0';
  }

  @override
  String get effectsDurationUntilRemoved => 'Até remover';

  @override
  String effectsLockedActions(String actions) {
    return 'Ações bloqueadas: $actions';
  }

  @override
  String get effectsTapXToRemove => 'Toque no X para remover';

  @override
  String effectsRemove(String label) {
    return 'Remover $label';
  }

  @override
  String get lifeTitle => 'Controle de vida';

  @override
  String get lifeInstructions =>
      'Informe o valor e toque em diminuir ou aumentar.';

  @override
  String get lifeValueLabel => 'Valor';

  @override
  String get lifeValueHint => 'Ex.: 5';

  @override
  String lifeGain(int amount) {
    return 'Ganhar $amount';
  }

  @override
  String lifeRecover(int amount) {
    return 'Recuperar $amount';
  }

  @override
  String lifeLose(int amount) {
    return 'Perder $amount';
  }

  @override
  String lifeBarSemantics(String label, int player, int opponent) {
    return '$label · Você $player · Oponente $opponent';
  }

  @override
  String get resourcesTitle => 'Recursos';

  @override
  String get resourcesDon => 'DON!!';

  @override
  String get resourcesActionPoints => 'Pontos de ação';

  @override
  String get resourcesEnergy => 'Energia';

  @override
  String resourcesDecrease(String label) {
    return 'Diminuir $label';
  }

  @override
  String resourcesIncrease(String label) {
    return 'Aumentar $label';
  }

  @override
  String get setupEditTitle => 'Ajustar turno';

  @override
  String get setupTitle => 'Preparar partida';

  @override
  String get setupQuestion => 'Quem joga primeiro?';

  @override
  String get setupEditDescription =>
      'Corrija a ordem de turno sem alterar o placar em andamento.';

  @override
  String get setupDescription =>
      'Em qualquer TCG, a moeda define a ordem. Isso ativa lembretes e validações do primeiro turno.';

  @override
  String get setupEditLifeNote =>
      'O placar de vida atual não é afetado. Use o controle de vida para ajustar pontos durante a partida.';

  @override
  String get setupInitialLife => 'Pontos de vida iniciais';

  @override
  String get setupIGoFirst => 'Eu jogo primeiro';

  @override
  String get setupIWonCoin => 'Ganhei a moeda';

  @override
  String get setupOpponentGoesFirst => 'Oponente joga primeiro';

  @override
  String get setupISecond => 'Começo em segundo';

  @override
  String get targetPickerTitle => 'Escolha o alvo';

  @override
  String get targetPickerEmpty => 'Sem alvos no tabuleiro.';

  @override
  String get targetPickerConfirm => 'Confirmar alvo';

  @override
  String get trackerNotice =>
      'Tracker de turno. Ações com ícone de info pedem confirmação manual no tabuleiro.';

  @override
  String get trackerNoticeClose => 'Fechar aviso';

  @override
  String get trackerNoticeCloseSemantics => 'Fechar aviso do tracker';

  @override
  String turnOpponent(int turn) {
    return 'Turno $turn · Turno do oponente';
  }

  @override
  String get turnOpponentDone => 'Oponente terminou';

  @override
  String get turnYouGoFirst => 'Você joga primeiro';

  @override
  String get turnOpponentGoesFirst => 'Oponente joga primeiro';

  @override
  String turnNumber(int turn) {
    return 'Turno $turn';
  }

  @override
  String get turnChange => 'Alterar';

  @override
  String get outcomeWin => 'Vitória';

  @override
  String get outcomeLoss => 'Derrota';

  @override
  String get outcomeDraw => 'Empate';

  @override
  String get outcomeAbandoned => 'Abandonada';

  @override
  String get outcomeHeadlineWin => 'Vitória!';

  @override
  String get outcomeHeadlineEnded => 'Partida encerrada';

  @override
  String get historyEmptyTitle => 'Ainda sem partidas salvas';

  @override
  String get historyEmptyMessage =>
      'Encerre uma partida para ver o histórico aqui.';

  @override
  String get historyChooseGame => 'Escolher jogo';

  @override
  String historyDuration(String duration) {
    return 'Duração: $duration';
  }

  @override
  String get summaryNewAchievement => 'Nova conquista';

  @override
  String get summaryNewAchievements => 'Novas conquistas';

  @override
  String get summaryGoHome => 'Ir para o início';

  @override
  String get summarySeeHistory => 'Ver histórico';

  @override
  String summaryNewMatch(String gameName) {
    return 'Nova partida — $gameName';
  }

  @override
  String get summaryDuration => 'Duração';

  @override
  String get summaryFormat => 'Formato';

  @override
  String get summaryGamesPlayed => 'Jogos disputados';

  @override
  String get summaryFinalScore => 'Placar final';

  @override
  String get summaryNotes => 'Observações';

  @override
  String get achievementsEmptyTitle => 'Sem conquistas';

  @override
  String get achievementsEmptyMessage =>
      'As conquistas serão adicionadas em breve.';

  @override
  String get achievementUnlocked => 'Desbloqueada';

  @override
  String achievementProgress(int current, int target) {
    return '$current / $target';
  }

  @override
  String achievementsUnlockedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count conquistas desbloqueadas!',
      one: 'Conquista desbloqueada!',
    );
    return '$_temp0';
  }

  @override
  String get statsEmptyTitle => 'Sem dados ainda';

  @override
  String get statsEmptyMessage =>
      'Complete partidas para ver winrate, tempo médio e mais.';

  @override
  String get statsPlayNow => 'Jogar agora';

  @override
  String get statsMatches => 'Partidas';

  @override
  String get statsWinrate => 'Winrate';

  @override
  String get statsAverageTime => 'Tempo médio';

  @override
  String get statsSummary => 'Resumo';

  @override
  String get statsWins => 'Vitórias';

  @override
  String get statsLosses => 'Derrotas';

  @override
  String get statsDraws => 'Empates';

  @override
  String get statsAbandoned => 'Abandonadas';

  @override
  String get statsMatchesThisWeek => 'Partidas nesta semana';

  @override
  String get statsThisWeek => 'Nesta semana';

  @override
  String get statsGamesByTcg => 'Jogos por TCG';

  @override
  String get statsYourStats => 'Suas estatísticas';

  @override
  String get statsWeeklyFrequency => 'Frequência semanal';

  @override
  String get timerPause => 'Pausar';

  @override
  String get timerResume => 'Retomar';

  @override
  String get timerResetRound => 'Reiniciar rodada';

  @override
  String timerBo3Game(int game, int playerWins, int opponentWins) {
    return 'Jogo $game · $playerWins-$opponentWins';
  }

  @override
  String get timerTimeUp => 'Tempo esgotado';

  @override
  String get timerSeriesDone => 'Série concluída';

  @override
  String get timerPickerTitle => 'Escolha o timer';

  @override
  String get timerPickerHint => 'Você pode mudar o modo a cada nova partida.';

  @override
  String get timerProfileCasual => 'Casual';

  @override
  String get timerProfileBo1 => 'BO1';

  @override
  String get timerProfileBo3 => 'BO3';

  @override
  String get timerProfileRound => 'Timer de rodada';

  @override
  String get timerProfileCasualDescription => 'Cronômetro livre, sem limite.';

  @override
  String get timerProfileBo1Description =>
      'Partida única com timer de rodada (50 min).';

  @override
  String get timerProfileBo3Description => 'Melhor de 3 com timer por jogo.';

  @override
  String get timerProfileRoundDescription =>
      'Contagem regressiva configurável por rodada (50 min).';

  @override
  String get settingsExperience => 'Experiência';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsHapticsDescription =>
      'Feedback tátil em ações, fases e timer';

  @override
  String get settingsKeepScreenAwake => 'Manter tela ligada';

  @override
  String get settingsKeepScreenAwakeDescription =>
      'Evita que a tela apague durante a partida';

  @override
  String get settingsSounds => 'Sons';

  @override
  String get settingsSoundsDescription =>
      'Efeitos sonoros em ações, fases, timer e conquistas';

  @override
  String get settingsAccount => 'Conta';

  @override
  String get guestBannerTitle => 'Seu progresso está só neste aparelho';

  @override
  String guestBannerMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Vincule uma conta Google ou Apple para não perder suas $count partidas e conquistas.',
      one:
          'Vincule uma conta Google ou Apple para não perder sua partida e suas conquistas.',
    );
    return '$_temp0';
  }

  @override
  String get guestBannerDismiss => 'Agora não';

  @override
  String get guestLinkAccount => 'Vincular conta';

  @override
  String get guestLinkSheetMessage =>
      'Seu histórico continua igual, e você pode entrar com essa conta em outros aparelhos.';

  @override
  String get guestLinkGoogle => 'Vincular com Google';

  @override
  String get guestLinkApple => 'Vincular com Apple';

  @override
  String get guestLinkSuccess => 'Conta vinculada. Seu progresso está salvo.';

  @override
  String get settingsGuestTitle => 'Conta de convidado';

  @override
  String get settingsGuestMessage =>
      'Seu histórico fica só neste aparelho e se perde se você sair.';

  @override
  String get guestSignOutTitle => 'Sair da conta de convidado?';

  @override
  String guestSignOutMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Suas $count partidas e conquistas serão apagadas deste aparelho e não poderão ser recuperadas.',
      one:
          'Sua partida e suas conquistas serão apagadas deste aparelho e não poderão ser recuperadas.',
      zero: 'Seus dados de convidado serão apagados deste aparelho.',
    );
    return '$_temp0';
  }

  @override
  String get guestSignOutConfirm => 'Sair e apagar';

  @override
  String get guestSignOutFailed =>
      'Não foi possível sair agora. Tente de novo.';

  @override
  String get guestExistingTitle => 'Essa conta já existe';

  @override
  String guestExistingMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Levar suas $count partidas de convidado para ela?',
      one: 'Levar sua partida de convidado para ela?',
    );
    return '$_temp0';
  }

  @override
  String get guestExistingMerge => 'Levar partidas';

  @override
  String get guestExistingDiscard => 'Não levar';

  @override
  String guestSwitchedMerged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você entrou na sua conta e levou $count partidas.',
      one: 'Você entrou na sua conta e levou 1 partida.',
    );
    return '$_temp0';
  }

  @override
  String get guestSwitchedAccount => 'Você entrou na sua conta.';

  @override
  String get settingsSignOut => 'Sair da conta';

  @override
  String get settingsSignOutTitle => 'Sair da conta?';

  @override
  String get settingsSignOutMessage =>
      'A sessão atual será encerrada. Você pode entrar de novo a qualquer momento.';

  @override
  String get settingsSignOutConfirm => 'Sair';

  @override
  String get resumeInProgress => 'Partida em andamento';

  @override
  String get resumeDiscard => 'Descartar partida';

  @override
  String resumeContinueGame(String gameName) {
    return 'Continuar $gameName';
  }

  @override
  String get resumeMatch => 'Retomar partida';

  @override
  String get learnPromptQuestionLead => 'Você já sabe jogar';

  @override
  String learnPromptQuestionGame(String gameName) {
    return '$gameName?';
  }

  @override
  String get learnPromptDescription =>
      'Podemos mostrar as regras básicas antes da sua primeira partida.';

  @override
  String get learnPromptTeachMe => 'Não, me ensine!';

  @override
  String get learnPromptAlreadyKnow => 'Sim, já sei jogar';

  @override
  String get learnBasicRules => 'Regras Básicas';

  @override
  String learnTopicsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tópicos · leitura rápida',
      one: '1 tópico · leitura rápida',
    );
    return '$_temp0';
  }

  @override
  String get learnStartMatch => 'Começar partida';
}
