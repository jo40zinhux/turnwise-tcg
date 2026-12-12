import '../../../core/l10n/l10n.dart';
import '../domain/timer_profile.dart';

extension TimerProfileL10n on TimerProfile {
  String title(AppLocalizations l10n) {
    return switch (this) {
      TimerProfile.casual => l10n.timerProfileCasual,
      TimerProfile.bo1 => l10n.timerProfileBo1,
      TimerProfile.bo3 => l10n.timerProfileBo3,
      TimerProfile.round => l10n.timerProfileRound,
    };
  }

  String description(AppLocalizations l10n) {
    return switch (this) {
      TimerProfile.casual => l10n.timerProfileCasualDescription,
      TimerProfile.bo1 => l10n.timerProfileBo1Description,
      TimerProfile.bo3 => l10n.timerProfileBo3Description,
      TimerProfile.round => l10n.timerProfileRoundDescription,
    };
  }
}
