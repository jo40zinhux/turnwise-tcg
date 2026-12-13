enum AuthStatus { success, failure, cancelled }

/// Motivo de falha no login. O texto exibido fica na camada de apresentação
/// (ver `auth_failure_l10n.dart`), para o domínio não depender de idioma.
enum AuthFailure {
  guest,
  googleToken,
  google,
  apple,
  appleConnection,
  appleCredential,
  network,
  tooManyRequests,
  invalidCredential,
  accountExists,
  credentialInUse,
  operationNotAllowed,
  cancelled,
  unknown,
}

class AuthResult {
  final AuthStatus status;
  final AuthFailure? failure;

  /// Código bruto do provedor (ex.: FirebaseAuthException.code), quando houver.
  final String? errorCode;
  final String? userId;

  /// O convidado tentou vincular uma conta que já existe e a credencial dela
  /// ficou guardada: dá para entrar nessa conta com
  /// [AuthRepository.switchToExistingAccount] ou descartar.
  final bool existingAccountPending;

  const AuthResult._(
    this.status, {
    this.failure,
    this.errorCode,
    this.userId,
    this.existingAccountPending = false,
  });

  const AuthResult.success({String? userId})
      : this._(AuthStatus.success, userId: userId);

  const AuthResult.cancelled() : this._(AuthStatus.cancelled);

  const AuthResult.failure(
    AuthFailure failure, {
    String? errorCode,
    bool existingAccountPending = false,
  }) : this._(
          AuthStatus.failure,
          failure: failure,
          errorCode: errorCode,
          existingAccountPending: existingAccountPending,
        );

  bool get isSuccess => status == AuthStatus.success;
  bool get isCancelled => status == AuthStatus.cancelled;
}
