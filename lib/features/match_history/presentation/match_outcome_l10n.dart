import '../../../core/l10n/l10n.dart';
import '../domain/match_outcome.dart';

extension MatchOutcomeL10n on MatchOutcome {
  String label(AppLocalizations l10n) {
    return switch (this) {
      MatchOutcome.playerWin => l10n.outcomeWin,
      MatchOutcome.playerLoss => l10n.outcomeLoss,
      MatchOutcome.draw => l10n.outcomeDraw,
      MatchOutcome.abandoned => l10n.outcomeAbandoned,
    };
  }
}
