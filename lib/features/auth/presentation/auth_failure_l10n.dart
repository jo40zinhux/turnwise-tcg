import '../../../core/l10n/l10n.dart';
import '../domain/auth_result.dart';

extension AuthFailureL10n on AuthFailure {
  String message(AppLocalizations l10n, {String? errorCode}) {
    return switch (this) {
      AuthFailure.guest => l10n.authErrorGuest,
      AuthFailure.googleToken => l10n.authErrorGoogleToken,
      AuthFailure.google => l10n.authErrorGoogle,
      AuthFailure.apple => l10n.authErrorApple,
      AuthFailure.appleConnection => l10n.authErrorAppleConnection,
      AuthFailure.appleCredential => l10n.authErrorAppleCredential,
      AuthFailure.network => l10n.authErrorNetwork,
      AuthFailure.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthFailure.invalidCredential => l10n.authErrorInvalidCredential,
      AuthFailure.accountExists => l10n.authErrorAccountExists,
      AuthFailure.credentialInUse => l10n.authErrorCredentialInUse,
      AuthFailure.operationNotAllowed => l10n.authErrorOperationNotAllowed,
      AuthFailure.cancelled => l10n.authErrorCancelled,
      AuthFailure.unknown => errorCode == null
          ? l10n.authErrorGeneric
          : l10n.authErrorUnknown(errorCode),
    };
  }
}
