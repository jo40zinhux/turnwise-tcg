abstract final class AnalyticsEvents {
  static const matchStarted = 'match_started';
  static const matchResumed = 'match_resumed';
  static const matchEnded = 'match_ended';
  static const matchCompleted = 'match_completed';
  static const phaseAdvanced = 'phase_advanced';
  static const actionBlocked = 'action_blocked';
  static const matchValidationBlocked = 'match_validation_blocked';
  static const actionReverted = 'action_reverted';
  static const coachTipDismissed = 'coach_tip_dismissed';
  static const matchSetupCompleted = 'match_setup_completed';
  static const lifeAdjusted = 'life_adjusted';
  static const guestSignIn = 'guest_sign_in';
  static const googleSignIn = 'google_sign_in';
  static const appleSignIn = 'apple_sign_in';
  static const achievementUnlocked = 'achievement_unlocked';

  // Learning Hub
  static const learningPromptShown = 'learning_prompt_shown';
  static const learningPromptAnswered = 'learning_prompt_answered';
  static const learningHubOpened = 'learning_hub_opened';
  static const learningCompleted = 'learning_completed';
  static const learningMatchStartedFromHub = 'learning_match_started_from_hub';
}
