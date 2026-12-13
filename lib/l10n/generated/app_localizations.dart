import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
      : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('pt')];

  /// No description provided for @appTitle.
  ///
  /// In pt, this message translates to:
  /// **'TurnWise'**
  String get appTitle;

  /// No description provided for @commonCancel.
  ///
  /// In pt, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @commonContinue.
  ///
  /// In pt, this message translates to:
  /// **'Continuar'**
  String get commonContinue;

  /// No description provided for @commonGotIt.
  ///
  /// In pt, this message translates to:
  /// **'Entendi'**
  String get commonGotIt;

  /// No description provided for @commonRetry.
  ///
  /// In pt, this message translates to:
  /// **'Tentar novamente'**
  String get commonRetry;

  /// No description provided for @commonSeeAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todos'**
  String get commonSeeAll;

  /// No description provided for @commonSeeEverything.
  ///
  /// In pt, this message translates to:
  /// **'Ver tudo'**
  String get commonSeeEverything;

  /// No description provided for @commonYou.
  ///
  /// In pt, this message translates to:
  /// **'Você'**
  String get commonYou;

  /// No description provided for @commonOpponent.
  ///
  /// In pt, this message translates to:
  /// **'Oponente'**
  String get commonOpponent;

  /// No description provided for @commonUndo.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer'**
  String get commonUndo;

  /// No description provided for @commonEmptyValue.
  ///
  /// In pt, this message translates to:
  /// **'—'**
  String get commonEmptyValue;

  /// No description provided for @commonLoadDataError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os dados.'**
  String get commonLoadDataError;

  /// No description provided for @commonPlay.
  ///
  /// In pt, this message translates to:
  /// **'Jogar'**
  String get commonPlay;

  /// No description provided for @commonClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar'**
  String get commonClose;

  /// No description provided for @navHistory.
  ///
  /// In pt, this message translates to:
  /// **'Histórico'**
  String get navHistory;

  /// No description provided for @navAchievements.
  ///
  /// In pt, this message translates to:
  /// **'Conquistas'**
  String get navAchievements;

  /// No description provided for @navStats.
  ///
  /// In pt, this message translates to:
  /// **'Estatísticas'**
  String get navStats;

  /// No description provided for @navSettings.
  ///
  /// In pt, this message translates to:
  /// **'Configurações'**
  String get navSettings;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao\nTurnWise'**
  String get authWelcomeTitle;

  /// No description provided for @authTagline.
  ///
  /// In pt, this message translates to:
  /// **'Assistente de turno para mesas presenciais.'**
  String get authTagline;

  /// No description provided for @authPlayAsGuest.
  ///
  /// In pt, this message translates to:
  /// **'Jogar sem conta'**
  String get authPlayAsGuest;

  /// No description provided for @authOfflineHint.
  ///
  /// In pt, this message translates to:
  /// **'Funciona offline depois do primeiro acesso.'**
  String get authOfflineHint;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authContinueWithApple.
  ///
  /// In pt, this message translates to:
  /// **'Continuar com Apple'**
  String get authContinueWithApple;

  /// No description provided for @authErrorGeneric.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar. Tente novamente.'**
  String get authErrorGeneric;

  /// No description provided for @authErrorGuest.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar sem conta. Verifique sua conexão e tente novamente.'**
  String get authErrorGuest;

  /// No description provided for @authErrorGoogleToken.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível validar a conta Google. Tente novamente.'**
  String get authErrorGoogleToken;

  /// No description provided for @authErrorGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao entrar com Google. Verifique sua internet e tente novamente.'**
  String get authErrorGoogle;

  /// No description provided for @authErrorApple.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar com Apple.'**
  String get authErrorApple;

  /// No description provided for @authErrorAppleConnection.
  ///
  /// In pt, this message translates to:
  /// **'Falha ao entrar com Apple. Verifique sua conexão e tente novamente.'**
  String get authErrorAppleConnection;

  /// No description provided for @authErrorAppleCredential.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível obter a credencial Apple. Tente novamente.'**
  String get authErrorAppleCredential;

  /// No description provided for @authErrorNetwork.
  ///
  /// In pt, this message translates to:
  /// **'Sem conexão com a internet. Tente novamente ou use \"Jogar sem conta\".'**
  String get authErrorNetwork;

  /// No description provided for @authErrorTooManyRequests.
  ///
  /// In pt, this message translates to:
  /// **'Muitas tentativas. Aguarde um momento e tente de novo.'**
  String get authErrorTooManyRequests;

  /// No description provided for @authErrorInvalidCredential.
  ///
  /// In pt, this message translates to:
  /// **'Credencial inválida ou conta desativada. Tente outro método de acesso.'**
  String get authErrorInvalidCredential;

  /// No description provided for @authErrorAccountExists.
  ///
  /// In pt, this message translates to:
  /// **'Já existe uma conta com este e-mail. Entre com o método original.'**
  String get authErrorAccountExists;

  /// No description provided for @authErrorCredentialInUse.
  ///
  /// In pt, this message translates to:
  /// **'Esta conta já está vinculada a outro usuário.'**
  String get authErrorCredentialInUse;

  /// No description provided for @authErrorOperationNotAllowed.
  ///
  /// In pt, this message translates to:
  /// **'Este método de acesso não está ativo. Fale com o suporte.'**
  String get authErrorOperationNotAllowed;

  /// No description provided for @authErrorCancelled.
  ///
  /// In pt, this message translates to:
  /// **'Acesso cancelado.'**
  String get authErrorCancelled;

  /// No description provided for @authErrorUnknown.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível entrar ({code}). Tente novamente.'**
  String authErrorUnknown(String code);

  /// No description provided for @onboardingHeadline1.
  ///
  /// In pt, this message translates to:
  /// **'Jogue com confiança.'**
  String get onboardingHeadline1;

  /// No description provided for @onboardingHeadline2.
  ///
  /// In pt, this message translates to:
  /// **'Nunca perca uma ação importante.'**
  String get onboardingHeadline2;

  /// No description provided for @onboardingHeadline3.
  ///
  /// In pt, this message translates to:
  /// **'Evolua a cada partida.'**
  String get onboardingHeadline3;

  /// No description provided for @onboardingPage1.
  ///
  /// In pt, this message translates to:
  /// **'TurnWise é seu assistente inteligente para partidas presenciais de TCG.'**
  String get onboardingPage1;

  /// No description provided for @onboardingPage2.
  ///
  /// In pt, this message translates to:
  /// **'Checklist de turno, controle de prêmios e lembretes inteligentes durante a partida.'**
  String get onboardingPage2;

  /// No description provided for @onboardingPage3.
  ///
  /// In pt, this message translates to:
  /// **'Histórico, estatísticas e conquistas para acompanhar sua jornada.'**
  String get onboardingPage3;

  /// No description provided for @onboardingSkip.
  ///
  /// In pt, this message translates to:
  /// **'Pular'**
  String get onboardingSkip;

  /// No description provided for @onboardingStart.
  ///
  /// In pt, this message translates to:
  /// **'Começar'**
  String get onboardingStart;

  /// No description provided for @onboardingNext.
  ///
  /// In pt, this message translates to:
  /// **'Próximo'**
  String get onboardingNext;

  /// No description provided for @homeLoadGamesError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar os jogos.'**
  String get homeLoadGamesError;

  /// No description provided for @homeNoGamesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Nenhum jogo disponível'**
  String get homeNoGamesTitle;

  /// No description provided for @homeNoGamesMessage.
  ///
  /// In pt, this message translates to:
  /// **'Ainda não temos TCGs configurados. Volte em breve.'**
  String get homeNoGamesMessage;

  /// No description provided for @homeAllGames.
  ///
  /// In pt, this message translates to:
  /// **'Todos os jogos'**
  String get homeAllGames;

  /// No description provided for @homeAllGamesCount.
  ///
  /// In pt, this message translates to:
  /// **'Todos os jogos ({count})'**
  String homeAllGamesCount(int count);

  /// No description provided for @homePlayGame.
  ///
  /// In pt, this message translates to:
  /// **'Jogar!'**
  String get homePlayGame;

  /// No description provided for @homeCarouselHint.
  ///
  /// In pt, this message translates to:
  /// **'Deslize para ver mais jogos ou toque em Ver todos para a lista completa.'**
  String get homeCarouselHint;

  /// No description provided for @homeRecentGames.
  ///
  /// In pt, this message translates to:
  /// **'Jogos recentes'**
  String get homeRecentGames;

  /// No description provided for @homeRecentGamesCount.
  ///
  /// In pt, this message translates to:
  /// **'Jogos recentes ({count})'**
  String homeRecentGamesCount(int count);

  /// No description provided for @homeMatchCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 partida} other{{count} partidas}}'**
  String homeMatchCount(int count);

  /// No description provided for @homeHeaderResumeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Continue sua partida'**
  String get homeHeaderResumeTitle;

  /// No description provided for @homeHeaderWelcomeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Bem-vindo ao TurnWise'**
  String get homeHeaderWelcomeTitle;

  /// No description provided for @homeHeaderResumeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Retome {gameName} ou explore seu painel.'**
  String homeHeaderResumeSubtitle(String gameName);

  /// No description provided for @homeHeaderWelcomeSubtitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu painel de TCG: estatísticas, atalhos e jogos em um só lugar.'**
  String get homeHeaderWelcomeSubtitle;

  /// No description provided for @homeExplore.
  ///
  /// In pt, this message translates to:
  /// **'Explorar'**
  String get homeExplore;

  /// No description provided for @homeSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get homeSummary;

  /// No description provided for @homePickGameOrLearn.
  ///
  /// In pt, this message translates to:
  /// **'Toque para jogar · mantenha pressionado para ver as regras básicas.'**
  String get homePickGameOrLearn;

  /// No description provided for @homePickGame.
  ///
  /// In pt, this message translates to:
  /// **'Escolha um jogo para começar uma partida.'**
  String get homePickGame;

  /// No description provided for @matchLoading.
  ///
  /// In pt, this message translates to:
  /// **'Carregando...'**
  String get matchLoading;

  /// No description provided for @matchLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar'**
  String get matchLoadError;

  /// No description provided for @matchOptionsTooltip.
  ///
  /// In pt, this message translates to:
  /// **'Opções da partida'**
  String get matchOptionsTooltip;

  /// No description provided for @matchWhoGoesFirst.
  ///
  /// In pt, this message translates to:
  /// **'Quem joga primeiro'**
  String get matchWhoGoesFirst;

  /// No description provided for @matchEnd.
  ///
  /// In pt, this message translates to:
  /// **'Encerrar partida'**
  String get matchEnd;

  /// No description provided for @matchRulesLoadError.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível carregar as regras deste jogo.'**
  String get matchRulesLoadError;

  /// No description provided for @matchBackToHome.
  ///
  /// In pt, this message translates to:
  /// **'Voltar ao início'**
  String get matchBackToHome;

  /// No description provided for @matchDiscardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Descartar partida?'**
  String get matchDiscardTitle;

  /// No description provided for @matchDiscardMessage.
  ///
  /// In pt, this message translates to:
  /// **'O progresso deste turno será perdido. Esta ação não pode ser desfeita.'**
  String get matchDiscardMessage;

  /// No description provided for @matchDiscardConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Descartar'**
  String get matchDiscardConfirm;

  /// No description provided for @matchCompleteQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Como terminou a partida?'**
  String get matchCompleteQuestion;

  /// No description provided for @matchNotesOptional.
  ///
  /// In pt, this message translates to:
  /// **'Observações (opcional)'**
  String get matchNotesOptional;

  /// No description provided for @matchSaveAndEnd.
  ///
  /// In pt, this message translates to:
  /// **'Salvar e encerrar'**
  String get matchSaveAndEnd;

  /// No description provided for @matchReminderConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirme esta regra no tabuleiro físico antes de continuar.'**
  String get matchReminderConfirm;

  /// No description provided for @boardNoFlags.
  ///
  /// In pt, this message translates to:
  /// **'{slots} · nenhum estado marcado'**
  String boardNoFlags(String slots);

  /// No description provided for @boardActiveFlags.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 estado ativo} other{{count} estados ativos}}'**
  String boardActiveFlags(int count);

  /// No description provided for @boardTargetRemoved.
  ///
  /// In pt, this message translates to:
  /// **'{label} removido'**
  String boardTargetRemoved(String label);

  /// No description provided for @boardCollapse.
  ///
  /// In pt, this message translates to:
  /// **'Recolher tabuleiro'**
  String get boardCollapse;

  /// No description provided for @boardExpand.
  ///
  /// In pt, this message translates to:
  /// **'Expandir tabuleiro'**
  String get boardExpand;

  /// No description provided for @boardExpanded.
  ///
  /// In pt, this message translates to:
  /// **'Tabuleiro expandido'**
  String get boardExpanded;

  /// No description provided for @boardCollapsed.
  ///
  /// In pt, this message translates to:
  /// **'Tabuleiro recolhido. {summary}'**
  String boardCollapsed(String summary);

  /// No description provided for @boardTitle.
  ///
  /// In pt, this message translates to:
  /// **'Tabuleiro'**
  String get boardTitle;

  /// No description provided for @boardUndoLast.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer última alteração'**
  String get boardUndoLast;

  /// No description provided for @boardUndoLastSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Desfazer última alteração no tabuleiro'**
  String get boardUndoLastSemantics;

  /// No description provided for @boardHint.
  ///
  /// In pt, this message translates to:
  /// **'Marque aqui o que está no tabuleiro físico. Toque para expandir.'**
  String get boardHint;

  /// No description provided for @boardAddTarget.
  ///
  /// In pt, this message translates to:
  /// **'Adicionar alvo'**
  String get boardAddTarget;

  /// No description provided for @boardRemoveTarget.
  ///
  /// In pt, this message translates to:
  /// **'Remover {label}'**
  String boardRemoveTarget(String label);

  /// No description provided for @boardFlagTapToUnmark.
  ///
  /// In pt, this message translates to:
  /// **'Toque para desmarcar'**
  String get boardFlagTapToUnmark;

  /// No description provided for @boardFlagTapToMark.
  ///
  /// In pt, this message translates to:
  /// **'Toque para marcar'**
  String get boardFlagTapToMark;

  /// No description provided for @boardFlagMarked.
  ///
  /// In pt, this message translates to:
  /// **'{label}, marcado'**
  String boardFlagMarked(String label);

  /// No description provided for @phasesShowAll.
  ///
  /// In pt, this message translates to:
  /// **'Ver todas as fases ({count})'**
  String phasesShowAll(int count);

  /// No description provided for @phasesShowCurrentOnly.
  ///
  /// In pt, this message translates to:
  /// **'Mostrar só a fase atual'**
  String get phasesShowCurrentOnly;

  /// No description provided for @phaseWaitOpponent.
  ///
  /// In pt, this message translates to:
  /// **'Aguarde o turno do oponente'**
  String get phaseWaitOpponent;

  /// No description provided for @phaseEndTurn.
  ///
  /// In pt, this message translates to:
  /// **'Terminar turno'**
  String get phaseEndTurn;

  /// No description provided for @phaseNext.
  ///
  /// In pt, this message translates to:
  /// **'Próxima fase'**
  String get phaseNext;

  /// No description provided for @phaseOpponentHint.
  ///
  /// In pt, this message translates to:
  /// **'Use \"Oponente terminou\" acima quando o oponente acabar o turno.'**
  String get phaseOpponentHint;

  /// No description provided for @phaseProgress.
  ///
  /// In pt, this message translates to:
  /// **'Fase {current} de {total}'**
  String phaseProgress(int current, int total);

  /// No description provided for @actionsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ações'**
  String get actionsTitle;

  /// No description provided for @actionsUndoHint.
  ///
  /// In pt, this message translates to:
  /// **'Tocou sem querer? Toque de novo (ou mantenha pressionado) para desfazer.'**
  String get actionsUndoHint;

  /// No description provided for @actionsNoneInPhase.
  ///
  /// In pt, this message translates to:
  /// **'Nenhuma ação nesta fase. Avance para a próxima.'**
  String get actionsNoneInPhase;

  /// No description provided for @actionChipTapToUndo.
  ///
  /// In pt, this message translates to:
  /// **'Toque para desfazer'**
  String get actionChipTapToUndo;

  /// No description provided for @actionChipHoldToUndo.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha pressionado para desfazer'**
  String get actionChipHoldToUndo;

  /// No description provided for @actionChipHoldForRule.
  ///
  /// In pt, this message translates to:
  /// **'Mantenha pressionado para ver a regra'**
  String get actionChipHoldForRule;

  /// No description provided for @actionChipExhausted.
  ///
  /// In pt, this message translates to:
  /// **'Limite atingido neste turno'**
  String get actionChipExhausted;

  /// No description provided for @actionChipRecord.
  ///
  /// In pt, this message translates to:
  /// **'Registra a ação e confirma a regra no tabuleiro'**
  String get actionChipRecord;

  /// No description provided for @checkupMarkDone.
  ///
  /// In pt, this message translates to:
  /// **'Marcar como feito'**
  String get checkupMarkDone;

  /// No description provided for @effectsTitle.
  ///
  /// In pt, this message translates to:
  /// **'Estado da mesa'**
  String get effectsTitle;

  /// No description provided for @effectsMark.
  ///
  /// In pt, this message translates to:
  /// **'Marcar efeito'**
  String get effectsMark;

  /// No description provided for @effectsEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem efeitos ativos. Use \"Marcar efeito\" para condições entre turnos.'**
  String get effectsEmpty;

  /// No description provided for @effectsDurationTurns.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 turno} other{{count} turnos}}'**
  String effectsDurationTurns(int count);

  /// No description provided for @effectsDurationPhases.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 fase} other{{count} fases}}'**
  String effectsDurationPhases(int count);

  /// No description provided for @effectsDurationUntilRemoved.
  ///
  /// In pt, this message translates to:
  /// **'Até remover'**
  String get effectsDurationUntilRemoved;

  /// No description provided for @effectsLockedActions.
  ///
  /// In pt, this message translates to:
  /// **'Ações bloqueadas: {actions}'**
  String effectsLockedActions(String actions);

  /// No description provided for @effectsTapXToRemove.
  ///
  /// In pt, this message translates to:
  /// **'Toque no X para remover'**
  String get effectsTapXToRemove;

  /// No description provided for @effectsRemove.
  ///
  /// In pt, this message translates to:
  /// **'Remover {label}'**
  String effectsRemove(String label);

  /// No description provided for @lifeTitle.
  ///
  /// In pt, this message translates to:
  /// **'Controle de vida'**
  String get lifeTitle;

  /// No description provided for @lifeInstructions.
  ///
  /// In pt, this message translates to:
  /// **'Informe o valor e toque em diminuir ou aumentar.'**
  String get lifeInstructions;

  /// No description provided for @lifeValueLabel.
  ///
  /// In pt, this message translates to:
  /// **'Valor'**
  String get lifeValueLabel;

  /// No description provided for @lifeValueHint.
  ///
  /// In pt, this message translates to:
  /// **'Ex.: 5'**
  String get lifeValueHint;

  /// No description provided for @lifeGain.
  ///
  /// In pt, this message translates to:
  /// **'Ganhar {amount}'**
  String lifeGain(int amount);

  /// No description provided for @lifeRecover.
  ///
  /// In pt, this message translates to:
  /// **'Recuperar {amount}'**
  String lifeRecover(int amount);

  /// No description provided for @lifeLose.
  ///
  /// In pt, this message translates to:
  /// **'Perder {amount}'**
  String lifeLose(int amount);

  /// No description provided for @lifeBarSemantics.
  ///
  /// In pt, this message translates to:
  /// **'{label} · Você {player} · Oponente {opponent}'**
  String lifeBarSemantics(String label, int player, int opponent);

  /// No description provided for @resourcesTitle.
  ///
  /// In pt, this message translates to:
  /// **'Recursos'**
  String get resourcesTitle;

  /// No description provided for @resourcesDon.
  ///
  /// In pt, this message translates to:
  /// **'DON!!'**
  String get resourcesDon;

  /// No description provided for @resourcesActionPoints.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de ação'**
  String get resourcesActionPoints;

  /// No description provided for @resourcesEnergy.
  ///
  /// In pt, this message translates to:
  /// **'Energia'**
  String get resourcesEnergy;

  /// No description provided for @resourcesDecrease.
  ///
  /// In pt, this message translates to:
  /// **'Diminuir {label}'**
  String resourcesDecrease(String label);

  /// No description provided for @resourcesIncrease.
  ///
  /// In pt, this message translates to:
  /// **'Aumentar {label}'**
  String resourcesIncrease(String label);

  /// No description provided for @setupEditTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ajustar turno'**
  String get setupEditTitle;

  /// No description provided for @setupTitle.
  ///
  /// In pt, this message translates to:
  /// **'Preparar partida'**
  String get setupTitle;

  /// No description provided for @setupQuestion.
  ///
  /// In pt, this message translates to:
  /// **'Quem joga primeiro?'**
  String get setupQuestion;

  /// No description provided for @setupEditDescription.
  ///
  /// In pt, this message translates to:
  /// **'Corrija a ordem de turno sem alterar o placar em andamento.'**
  String get setupEditDescription;

  /// No description provided for @setupDescription.
  ///
  /// In pt, this message translates to:
  /// **'Em qualquer TCG, a moeda define a ordem. Isso ativa lembretes e validações do primeiro turno.'**
  String get setupDescription;

  /// No description provided for @setupEditLifeNote.
  ///
  /// In pt, this message translates to:
  /// **'O placar de vida atual não é afetado. Use o controle de vida para ajustar pontos durante a partida.'**
  String get setupEditLifeNote;

  /// No description provided for @setupInitialLife.
  ///
  /// In pt, this message translates to:
  /// **'Pontos de vida iniciais'**
  String get setupInitialLife;

  /// No description provided for @setupIGoFirst.
  ///
  /// In pt, this message translates to:
  /// **'Eu jogo primeiro'**
  String get setupIGoFirst;

  /// No description provided for @setupIWonCoin.
  ///
  /// In pt, this message translates to:
  /// **'Ganhei a moeda'**
  String get setupIWonCoin;

  /// No description provided for @setupOpponentGoesFirst.
  ///
  /// In pt, this message translates to:
  /// **'Oponente joga primeiro'**
  String get setupOpponentGoesFirst;

  /// No description provided for @setupISecond.
  ///
  /// In pt, this message translates to:
  /// **'Começo em segundo'**
  String get setupISecond;

  /// No description provided for @targetPickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o alvo'**
  String get targetPickerTitle;

  /// No description provided for @targetPickerEmpty.
  ///
  /// In pt, this message translates to:
  /// **'Sem alvos no tabuleiro.'**
  String get targetPickerEmpty;

  /// No description provided for @targetPickerConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Confirmar alvo'**
  String get targetPickerConfirm;

  /// No description provided for @trackerNotice.
  ///
  /// In pt, this message translates to:
  /// **'Tracker de turno. Ações com ícone de info pedem confirmação manual no tabuleiro.'**
  String get trackerNotice;

  /// No description provided for @trackerNoticeClose.
  ///
  /// In pt, this message translates to:
  /// **'Fechar aviso'**
  String get trackerNoticeClose;

  /// No description provided for @trackerNoticeCloseSemantics.
  ///
  /// In pt, this message translates to:
  /// **'Fechar aviso do tracker'**
  String get trackerNoticeCloseSemantics;

  /// No description provided for @turnOpponent.
  ///
  /// In pt, this message translates to:
  /// **'Turno {turn} · Turno do oponente'**
  String turnOpponent(int turn);

  /// No description provided for @turnOpponentDone.
  ///
  /// In pt, this message translates to:
  /// **'Oponente terminou'**
  String get turnOpponentDone;

  /// No description provided for @turnYouGoFirst.
  ///
  /// In pt, this message translates to:
  /// **'Você joga primeiro'**
  String get turnYouGoFirst;

  /// No description provided for @turnOpponentGoesFirst.
  ///
  /// In pt, this message translates to:
  /// **'Oponente joga primeiro'**
  String get turnOpponentGoesFirst;

  /// No description provided for @turnNumber.
  ///
  /// In pt, this message translates to:
  /// **'Turno {turn}'**
  String turnNumber(int turn);

  /// No description provided for @turnChange.
  ///
  /// In pt, this message translates to:
  /// **'Alterar'**
  String get turnChange;

  /// No description provided for @outcomeWin.
  ///
  /// In pt, this message translates to:
  /// **'Vitória'**
  String get outcomeWin;

  /// No description provided for @outcomeLoss.
  ///
  /// In pt, this message translates to:
  /// **'Derrota'**
  String get outcomeLoss;

  /// No description provided for @outcomeDraw.
  ///
  /// In pt, this message translates to:
  /// **'Empate'**
  String get outcomeDraw;

  /// No description provided for @outcomeAbandoned.
  ///
  /// In pt, this message translates to:
  /// **'Abandonada'**
  String get outcomeAbandoned;

  /// No description provided for @outcomeHeadlineWin.
  ///
  /// In pt, this message translates to:
  /// **'Vitória!'**
  String get outcomeHeadlineWin;

  /// No description provided for @outcomeHeadlineEnded.
  ///
  /// In pt, this message translates to:
  /// **'Partida encerrada'**
  String get outcomeHeadlineEnded;

  /// No description provided for @historyEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Ainda sem partidas salvas'**
  String get historyEmptyTitle;

  /// No description provided for @historyEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Encerre uma partida para ver o histórico aqui.'**
  String get historyEmptyMessage;

  /// No description provided for @historyChooseGame.
  ///
  /// In pt, this message translates to:
  /// **'Escolher jogo'**
  String get historyChooseGame;

  /// No description provided for @historyDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração: {duration}'**
  String historyDuration(String duration);

  /// No description provided for @summaryNewAchievement.
  ///
  /// In pt, this message translates to:
  /// **'Nova conquista'**
  String get summaryNewAchievement;

  /// No description provided for @summaryNewAchievements.
  ///
  /// In pt, this message translates to:
  /// **'Novas conquistas'**
  String get summaryNewAchievements;

  /// No description provided for @summaryGoHome.
  ///
  /// In pt, this message translates to:
  /// **'Ir para o início'**
  String get summaryGoHome;

  /// No description provided for @summarySeeHistory.
  ///
  /// In pt, this message translates to:
  /// **'Ver histórico'**
  String get summarySeeHistory;

  /// No description provided for @summaryNewMatch.
  ///
  /// In pt, this message translates to:
  /// **'Nova partida — {gameName}'**
  String summaryNewMatch(String gameName);

  /// No description provided for @summaryDuration.
  ///
  /// In pt, this message translates to:
  /// **'Duração'**
  String get summaryDuration;

  /// No description provided for @summaryFormat.
  ///
  /// In pt, this message translates to:
  /// **'Formato'**
  String get summaryFormat;

  /// No description provided for @summaryGamesPlayed.
  ///
  /// In pt, this message translates to:
  /// **'Jogos disputados'**
  String get summaryGamesPlayed;

  /// No description provided for @summaryFinalScore.
  ///
  /// In pt, this message translates to:
  /// **'Placar final'**
  String get summaryFinalScore;

  /// No description provided for @summaryNotes.
  ///
  /// In pt, this message translates to:
  /// **'Observações'**
  String get summaryNotes;

  /// No description provided for @achievementsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem conquistas'**
  String get achievementsEmptyTitle;

  /// No description provided for @achievementsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'As conquistas serão adicionadas em breve.'**
  String get achievementsEmptyMessage;

  /// No description provided for @achievementUnlocked.
  ///
  /// In pt, this message translates to:
  /// **'Desbloqueada'**
  String get achievementUnlocked;

  /// No description provided for @achievementProgress.
  ///
  /// In pt, this message translates to:
  /// **'{current} / {target}'**
  String achievementProgress(int current, int target);

  /// No description provided for @achievementsUnlockedCount.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Conquista desbloqueada!} other{{count} conquistas desbloqueadas!}}'**
  String achievementsUnlockedCount(int count);

  /// No description provided for @statsEmptyTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sem dados ainda'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyMessage.
  ///
  /// In pt, this message translates to:
  /// **'Complete partidas para ver winrate, tempo médio e mais.'**
  String get statsEmptyMessage;

  /// No description provided for @statsPlayNow.
  ///
  /// In pt, this message translates to:
  /// **'Jogar agora'**
  String get statsPlayNow;

  /// No description provided for @statsMatches.
  ///
  /// In pt, this message translates to:
  /// **'Partidas'**
  String get statsMatches;

  /// No description provided for @statsWinrate.
  ///
  /// In pt, this message translates to:
  /// **'Winrate'**
  String get statsWinrate;

  /// No description provided for @statsAverageTime.
  ///
  /// In pt, this message translates to:
  /// **'Tempo médio'**
  String get statsAverageTime;

  /// No description provided for @statsSummary.
  ///
  /// In pt, this message translates to:
  /// **'Resumo'**
  String get statsSummary;

  /// No description provided for @statsWins.
  ///
  /// In pt, this message translates to:
  /// **'Vitórias'**
  String get statsWins;

  /// No description provided for @statsLosses.
  ///
  /// In pt, this message translates to:
  /// **'Derrotas'**
  String get statsLosses;

  /// No description provided for @statsDraws.
  ///
  /// In pt, this message translates to:
  /// **'Empates'**
  String get statsDraws;

  /// No description provided for @statsAbandoned.
  ///
  /// In pt, this message translates to:
  /// **'Abandonadas'**
  String get statsAbandoned;

  /// No description provided for @statsMatchesThisWeek.
  ///
  /// In pt, this message translates to:
  /// **'Partidas nesta semana'**
  String get statsMatchesThisWeek;

  /// No description provided for @statsThisWeek.
  ///
  /// In pt, this message translates to:
  /// **'Nesta semana'**
  String get statsThisWeek;

  /// No description provided for @statsGamesByTcg.
  ///
  /// In pt, this message translates to:
  /// **'Jogos por TCG'**
  String get statsGamesByTcg;

  /// No description provided for @statsYourStats.
  ///
  /// In pt, this message translates to:
  /// **'Suas estatísticas'**
  String get statsYourStats;

  /// No description provided for @statsWeeklyFrequency.
  ///
  /// In pt, this message translates to:
  /// **'Frequência semanal'**
  String get statsWeeklyFrequency;

  /// No description provided for @timerPause.
  ///
  /// In pt, this message translates to:
  /// **'Pausar'**
  String get timerPause;

  /// No description provided for @timerResume.
  ///
  /// In pt, this message translates to:
  /// **'Retomar'**
  String get timerResume;

  /// No description provided for @timerResetRound.
  ///
  /// In pt, this message translates to:
  /// **'Reiniciar rodada'**
  String get timerResetRound;

  /// No description provided for @timerBo3Game.
  ///
  /// In pt, this message translates to:
  /// **'Jogo {game} · {playerWins}-{opponentWins}'**
  String timerBo3Game(int game, int playerWins, int opponentWins);

  /// No description provided for @timerTimeUp.
  ///
  /// In pt, this message translates to:
  /// **'Tempo esgotado'**
  String get timerTimeUp;

  /// No description provided for @timerSeriesDone.
  ///
  /// In pt, this message translates to:
  /// **'Série concluída'**
  String get timerSeriesDone;

  /// No description provided for @timerPickerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Escolha o timer'**
  String get timerPickerTitle;

  /// No description provided for @timerPickerHint.
  ///
  /// In pt, this message translates to:
  /// **'Você pode mudar o modo a cada nova partida.'**
  String get timerPickerHint;

  /// No description provided for @timerProfileCasual.
  ///
  /// In pt, this message translates to:
  /// **'Casual'**
  String get timerProfileCasual;

  /// No description provided for @timerProfileBo1.
  ///
  /// In pt, this message translates to:
  /// **'BO1'**
  String get timerProfileBo1;

  /// No description provided for @timerProfileBo3.
  ///
  /// In pt, this message translates to:
  /// **'BO3'**
  String get timerProfileBo3;

  /// No description provided for @timerProfileRound.
  ///
  /// In pt, this message translates to:
  /// **'Timer de rodada'**
  String get timerProfileRound;

  /// No description provided for @timerProfileCasualDescription.
  ///
  /// In pt, this message translates to:
  /// **'Cronômetro livre, sem limite.'**
  String get timerProfileCasualDescription;

  /// No description provided for @timerProfileBo1Description.
  ///
  /// In pt, this message translates to:
  /// **'Partida única com timer de rodada (50 min).'**
  String get timerProfileBo1Description;

  /// No description provided for @timerProfileBo3Description.
  ///
  /// In pt, this message translates to:
  /// **'Melhor de 3 com timer por jogo.'**
  String get timerProfileBo3Description;

  /// No description provided for @timerProfileRoundDescription.
  ///
  /// In pt, this message translates to:
  /// **'Contagem regressiva configurável por rodada (50 min).'**
  String get timerProfileRoundDescription;

  /// No description provided for @settingsExperience.
  ///
  /// In pt, this message translates to:
  /// **'Experiência'**
  String get settingsExperience;

  /// No description provided for @settingsHaptics.
  ///
  /// In pt, this message translates to:
  /// **'Vibração'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsDescription.
  ///
  /// In pt, this message translates to:
  /// **'Feedback tátil em ações, fases e timer'**
  String get settingsHapticsDescription;

  /// No description provided for @settingsKeepScreenAwake.
  ///
  /// In pt, this message translates to:
  /// **'Manter tela ligada'**
  String get settingsKeepScreenAwake;

  /// No description provided for @settingsKeepScreenAwakeDescription.
  ///
  /// In pt, this message translates to:
  /// **'Evita que a tela apague durante a partida'**
  String get settingsKeepScreenAwakeDescription;

  /// No description provided for @settingsSounds.
  ///
  /// In pt, this message translates to:
  /// **'Sons'**
  String get settingsSounds;

  /// No description provided for @settingsSoundsDescription.
  ///
  /// In pt, this message translates to:
  /// **'Efeitos sonoros em ações, fases, timer e conquistas'**
  String get settingsSoundsDescription;

  /// No description provided for @settingsAccount.
  ///
  /// In pt, this message translates to:
  /// **'Conta'**
  String get settingsAccount;

  /// No description provided for @guestBannerTitle.
  ///
  /// In pt, this message translates to:
  /// **'Seu progresso está só neste aparelho'**
  String get guestBannerTitle;

  /// No description provided for @guestBannerMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Vincule uma conta Google ou Apple para não perder sua partida e suas conquistas.} other{Vincule uma conta Google ou Apple para não perder suas {count} partidas e conquistas.}}'**
  String guestBannerMessage(int count);

  /// No description provided for @guestBannerDismiss.
  ///
  /// In pt, this message translates to:
  /// **'Agora não'**
  String get guestBannerDismiss;

  /// No description provided for @guestLinkAccount.
  ///
  /// In pt, this message translates to:
  /// **'Vincular conta'**
  String get guestLinkAccount;

  /// No description provided for @guestLinkSheetMessage.
  ///
  /// In pt, this message translates to:
  /// **'Seu histórico continua igual, e você pode entrar com essa conta em outros aparelhos.'**
  String get guestLinkSheetMessage;

  /// No description provided for @guestLinkGoogle.
  ///
  /// In pt, this message translates to:
  /// **'Vincular com Google'**
  String get guestLinkGoogle;

  /// No description provided for @guestLinkApple.
  ///
  /// In pt, this message translates to:
  /// **'Vincular com Apple'**
  String get guestLinkApple;

  /// No description provided for @guestLinkSuccess.
  ///
  /// In pt, this message translates to:
  /// **'Conta vinculada. Seu progresso está salvo.'**
  String get guestLinkSuccess;

  /// No description provided for @settingsGuestTitle.
  ///
  /// In pt, this message translates to:
  /// **'Conta de convidado'**
  String get settingsGuestTitle;

  /// No description provided for @settingsGuestMessage.
  ///
  /// In pt, this message translates to:
  /// **'Seu histórico fica só neste aparelho e se perde se você sair.'**
  String get settingsGuestMessage;

  /// No description provided for @guestSignOutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta de convidado?'**
  String get guestSignOutTitle;

  /// No description provided for @guestSignOutMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =0{Seus dados de convidado serão apagados deste aparelho.} =1{Sua partida e suas conquistas serão apagadas deste aparelho e não poderão ser recuperadas.} other{Suas {count} partidas e conquistas serão apagadas deste aparelho e não poderão ser recuperadas.}}'**
  String guestSignOutMessage(int count);

  /// No description provided for @guestSignOutConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair e apagar'**
  String get guestSignOutConfirm;

  /// No description provided for @guestSignOutFailed.
  ///
  /// In pt, this message translates to:
  /// **'Não foi possível sair agora. Tente de novo.'**
  String get guestSignOutFailed;

  /// No description provided for @guestExistingTitle.
  ///
  /// In pt, this message translates to:
  /// **'Essa conta já existe'**
  String get guestExistingTitle;

  /// No description provided for @guestExistingMessage.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Levar sua partida de convidado para ela?} other{Levar suas {count} partidas de convidado para ela?}}'**
  String guestExistingMessage(int count);

  /// No description provided for @guestExistingMerge.
  ///
  /// In pt, this message translates to:
  /// **'Levar partidas'**
  String get guestExistingMerge;

  /// No description provided for @guestExistingDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Não levar'**
  String get guestExistingDiscard;

  /// No description provided for @guestSwitchedMerged.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{Você entrou na sua conta e levou 1 partida.} other{Você entrou na sua conta e levou {count} partidas.}}'**
  String guestSwitchedMerged(int count);

  /// No description provided for @guestSwitchedAccount.
  ///
  /// In pt, this message translates to:
  /// **'Você entrou na sua conta.'**
  String get guestSwitchedAccount;

  /// No description provided for @settingsSignOut.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta'**
  String get settingsSignOut;

  /// No description provided for @settingsSignOutTitle.
  ///
  /// In pt, this message translates to:
  /// **'Sair da conta?'**
  String get settingsSignOutTitle;

  /// No description provided for @settingsSignOutMessage.
  ///
  /// In pt, this message translates to:
  /// **'A sessão atual será encerrada. Você pode entrar de novo a qualquer momento.'**
  String get settingsSignOutMessage;

  /// No description provided for @settingsSignOutConfirm.
  ///
  /// In pt, this message translates to:
  /// **'Sair'**
  String get settingsSignOutConfirm;

  /// No description provided for @resumeInProgress.
  ///
  /// In pt, this message translates to:
  /// **'Partida em andamento'**
  String get resumeInProgress;

  /// No description provided for @resumeDiscard.
  ///
  /// In pt, this message translates to:
  /// **'Descartar partida'**
  String get resumeDiscard;

  /// No description provided for @resumeContinueGame.
  ///
  /// In pt, this message translates to:
  /// **'Continuar {gameName}'**
  String resumeContinueGame(String gameName);

  /// No description provided for @resumeMatch.
  ///
  /// In pt, this message translates to:
  /// **'Retomar partida'**
  String get resumeMatch;

  /// No description provided for @learnPromptQuestionLead.
  ///
  /// In pt, this message translates to:
  /// **'Você já sabe jogar'**
  String get learnPromptQuestionLead;

  /// No description provided for @learnPromptQuestionGame.
  ///
  /// In pt, this message translates to:
  /// **'{gameName}?'**
  String learnPromptQuestionGame(String gameName);

  /// No description provided for @learnPromptDescription.
  ///
  /// In pt, this message translates to:
  /// **'Podemos mostrar as regras básicas antes da sua primeira partida.'**
  String get learnPromptDescription;

  /// No description provided for @learnPromptTeachMe.
  ///
  /// In pt, this message translates to:
  /// **'Não, me ensine!'**
  String get learnPromptTeachMe;

  /// No description provided for @learnPromptAlreadyKnow.
  ///
  /// In pt, this message translates to:
  /// **'Sim, já sei jogar'**
  String get learnPromptAlreadyKnow;

  /// No description provided for @learnBasicRules.
  ///
  /// In pt, this message translates to:
  /// **'Regras Básicas'**
  String get learnBasicRules;

  /// No description provided for @learnTopicsSummary.
  ///
  /// In pt, this message translates to:
  /// **'{count, plural, =1{1 tópico · leitura rápida} other{{count} tópicos · leitura rápida}}'**
  String learnTopicsSummary(int count);

  /// No description provided for @learnStartMatch.
  ///
  /// In pt, this message translates to:
  /// **'Começar partida'**
  String get learnStartMatch;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
