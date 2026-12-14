import 'dart:io' show Platform;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_result.dart';
import 'apple_auth_nonce.dart';
import 'google_sign_in_gateway.dart';

class FirebaseAuthRepository implements AuthRepository {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  /// Devolve o Google Sign-In já inicializado (veja [GoogleSignInGateway]).
  final Future<GoogleSignIn> Function() _googleSignIn;

  /// Credencial de uma conta existente, guardada até o convidado decidir.
  AuthCredential? _pendingCredential;

  FirebaseAuthRepository({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    Future<GoogleSignIn> Function()? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _googleSignIn = googleSignIn ?? GoogleSignInGateway.ready;

  @override
  Stream<AuthUser?> authStateChanges() {
    return _auth.authStateChanges().map((user) {
      if (user == null) return null;
      return AuthUser(uid: user.uid, isAnonymous: user.isAnonymous);
    });
  }

  @override
  Stream<AuthUser?> userChanges() {
    return _auth.userChanges().map((user) {
      if (user == null) return null;
      return AuthUser(uid: user.uid, isAnonymous: user.isAnonymous);
    });
  }

  @override
  Future<AuthResult> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      await _saveUserToFirestore(userCredential.user);
      return AuthResult.success(userId: userCredential.user?.uid);
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (e, stack) {
      debugPrint('Failed to sign in anonymously: $e\n$stack');
      return const AuthResult.failure(AuthFailure.guest);
    }
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    try {
      final googleSignIn = await _googleSignIn();
      if (!googleSignIn.supportsAuthenticate()) {
        debugPrint('Google Sign-In: authenticate() not supported here.');
        return const AuthResult.failure(AuthFailure.google);
      }

      final googleUser = await googleSignIn.authenticate();

      // No google_sign_in 7 só vem o idToken; é o que o Firebase precisa.
      final idToken = googleUser.authentication.idToken;
      if (idToken == null) {
        debugPrint(
          'Google Sign-In: idToken is null. '
          'Check serverClientId (web) and SHA-1 in Firebase Console.',
        );
        return const AuthResult.failure(AuthFailure.googleToken);
      }

      final credential = GoogleAuthProvider.credential(idToken: idToken);

      final userCredential = await _signInOrLink(credential);
      await _saveUserToFirestore(userCredential.user);
      return AuthResult.success(userId: userCredential.user?.uid);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return const AuthResult.cancelled();
      }
      debugPrint('Google Sign-In error: ${e.code} ${e.description}');
      return const AuthResult.failure(AuthFailure.google);
    } on FirebaseAuthException catch (e) {
      debugPrint('Google FirebaseAuthException: ${e.code} ${e.message}');
      return _mapAuthError(e);
    } catch (e, stack) {
      debugPrint('Failed to sign in with Google: $e\n$stack');
      return const AuthResult.failure(AuthFailure.google);
    }
  }

  @override
  Future<AuthResult> signInWithApple() async {
    try {
      if (!kIsWeb && Platform.isIOS) {
        return await _signInWithAppleNative();
      }
      return await _signInWithAppleOAuthProvider();
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return const AuthResult.cancelled();
      }
      debugPrint('Apple authorization error: ${e.code}');
      return const AuthResult.failure(AuthFailure.apple);
    } on FirebaseAuthException catch (e) {
      debugPrint('Apple FirebaseAuthException: ${e.code} ${e.message}');
      return _mapAuthError(e);
    } catch (e, stack) {
      debugPrint('Failed to sign in with Apple: $e\n$stack');
      return const AuthResult.failure(AuthFailure.appleConnection);
    }
  }

  /// Native Sign in with Apple (iOS) — nonce + [AppleAuthProvider.credentialWithIDToken].
  Future<AuthResult> _signInWithAppleNative() async {
    final rawNonce = generateAppleSignInRawNonce();
    final hashedNonce = sha256Nonce(rawNonce);

    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );

    final idToken = appleCredential.identityToken;
    if (idToken == null) {
      return const AuthResult.failure(AuthFailure.appleCredential);
    }

    final fullName = AppleFullPersonName(
      givenName: appleCredential.givenName,
      familyName: appleCredential.familyName,
    );

    final credential = AppleAuthProvider.credentialWithIDToken(
      idToken,
      rawNonce,
      fullName,
    );

    final userCredential = await _signInOrLink(credential);
    await _updateAppleDisplayName(userCredential.user, appleCredential);
    await _saveUserToFirestore(userCredential.user);
    return AuthResult.success(userId: userCredential.user?.uid);
  }

  /// OAuth web flow (Android) — uses Firebase handler:
  /// https://turnwise-tcg.firebaseapp.com/__/auth/handler
  Future<AuthResult> _signInWithAppleOAuthProvider() async {
    final appleProvider = AppleAuthProvider()..addScope('email');
    appleProvider.setCustomParameters({'locale': 'pt'});

    final userCredential = await _signInOrLinkWithProvider(appleProvider);
    await _saveUserToFirestore(userCredential.user);
    return AuthResult.success(userId: userCredential.user?.uid);
  }

  Future<UserCredential> _signInOrLink(AuthCredential credential) async {
    final currentUser = _auth.currentUser;
    if (currentUser != null && currentUser.isAnonymous) {
      return currentUser.linkWithCredential(credential);
    }
    return _auth.signInWithCredential(credential);
  }

  Future<UserCredential> _signInOrLinkWithProvider(
    AuthProvider provider,
  ) async {
    final currentUser = _auth.currentUser;
    if (currentUser != null && currentUser.isAnonymous) {
      return currentUser.linkWithProvider(provider);
    }
    return _auth.signInWithProvider(provider);
  }

  Future<void> _updateAppleDisplayName(
    User? user,
    AuthorizationCredentialAppleID appleCredential,
  ) async {
    if (user == null) return;
    if (user.displayName != null && user.displayName!.isNotEmpty) return;

    final given = appleCredential.givenName;
    final family = appleCredential.familyName;
    if (given == null && family == null) return;

    final displayName = [given, family].whereType<String>().join(' ').trim();
    if (displayName.isEmpty) return;

    try {
      await user.updateDisplayName(displayName);
    } catch (e) {
      debugPrint('Apple display name update skipped: $e');
    }
  }

  @override
  Future<void> signOut() async {
    _pendingCredential = null;
    try {
      final googleSignIn = await _googleSignIn();
      await googleSignIn.signOut();
    } catch (e) {
      // Sair do Google é best-effort: não pode impedir o signOut do Firebase.
      debugPrint('Google Sign-In signOut skipped: $e');
    }
    await _auth.signOut();
  }

  @override
  Future<AuthResult> switchToExistingAccount() async {
    final credential = _pendingCredential;
    if (credential == null) {
      return const AuthResult.failure(AuthFailure.credentialInUse);
    }
    try {
      final userCredential = await _auth.signInWithCredential(credential);
      _pendingCredential = null;
      await _saveUserToFirestore(userCredential.user);
      return AuthResult.success(userId: userCredential.user?.uid);
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (e, stack) {
      debugPrint('Failed to switch to existing account: $e\n$stack');
      return const AuthResult.failure(AuthFailure.unknown);
    }
  }

  @override
  void discardPendingCredential() => _pendingCredential = null;

  @override
  Future<AuthResult> deleteGuestAccount() async {
    final user = _auth.currentUser;
    if (user == null || !user.isAnonymous) {
      return const AuthResult.failure(AuthFailure.guest);
    }
    try {
      final uid = user.uid;
      await user.delete();
      return AuthResult.success(userId: uid);
    } on FirebaseAuthException catch (e) {
      return _mapAuthError(e);
    } catch (e, stack) {
      debugPrint('Failed to delete guest account: $e\n$stack');
      return const AuthResult.failure(AuthFailure.unknown);
    }
  }

  Future<void> _saveUserToFirestore(User? user) async {
    if (user == null) return;

    try {
      final userDoc = _firestore.collection('users').doc(user.uid);
      final docSnapshot = await userDoc.get();

      if (!docSnapshot.exists) {
        await userDoc.set({
          'uid': user.uid,
          'email': user.email,
          'displayName': user.displayName ?? 'Anonymous User',
          'createdAt': FieldValue.serverTimestamp(),
          'lastLogin': FieldValue.serverTimestamp(),
          'isAnonymous': user.isAnonymous,
        });
      } else {
        await userDoc.update({
          'lastLogin': FieldValue.serverTimestamp(),
          'isAnonymous': user.isAnonymous,
          if (user.email != null) 'email': user.email,
          if (user.displayName != null) 'displayName': user.displayName,
        });
      }
    } catch (e, stack) {
      debugPrint('Firestore profile sync skipped: $e\n$stack');
    }
  }

  AuthResult _mapAuthError(FirebaseAuthException e) {
    if (e.code == 'credential-already-in-use' && e.credential != null) {
      _pendingCredential = e.credential;
      return AuthResult.failure(
        AuthFailure.credentialInUse,
        errorCode: e.code,
        existingAccountPending: true,
      );
    }
    final failure = switch (e.code) {
      'network-request-failed' => AuthFailure.network,
      'too-many-requests' => AuthFailure.tooManyRequests,
      'invalid-credential' || 'user-disabled' => AuthFailure.invalidCredential,
      'account-exists-with-different-credential' => AuthFailure.accountExists,
      'credential-already-in-use' => AuthFailure.credentialInUse,
      'operation-not-allowed' => AuthFailure.operationNotAllowed,
      'popup-closed-by-user' => AuthFailure.cancelled,
      _ => AuthFailure.unknown,
    };
    if (failure == AuthFailure.unknown) {
      debugPrint('Unhandled auth error code: ${e.code}');
    }
    return AuthResult.failure(failure, errorCode: e.code);
  }
}
