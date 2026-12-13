import 'auth_result.dart';

/// Auth user identifier exposed to presentation without Firebase types.
class AuthUser {
  final String uid;
  final bool isAnonymous;

  const AuthUser({required this.uid, required this.isAnonymous});

  @override
  bool operator ==(Object other) =>
      other is AuthUser && other.uid == uid && other.isAnonymous == isAnonymous;

  @override
  int get hashCode => Object.hash(uid, isAnonymous);
}

abstract class AuthRepository {
  Stream<AuthUser?> authStateChanges();

  /// Como [authStateChanges], mas também avisa quando o convidado vincula
  /// Google/Apple (o `uid` continua o mesmo e só `isAnonymous` muda).
  Stream<AuthUser?> userChanges();

  Future<AuthResult> signInAnonymously();

  Future<AuthResult> signInWithGoogle();

  Future<AuthResult> signInWithApple();

  Future<void> signOut();

  /// Entra na conta que já existia, usando a credencial guardada quando o
  /// vínculo do convidado falhou com `credential-already-in-use`.
  Future<AuthResult> switchToExistingAccount();

  /// Esquece a credencial guardada (o convidado decidiu continuar como está).
  void discardPendingCredential();

  /// Apaga o usuário convidado no Firebase, o que também encerra a sessão.
  Future<AuthResult> deleteGuestAccount();
}
