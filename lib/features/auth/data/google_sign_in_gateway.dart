import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

import 'auth_oauth_config.dart';

/// Configuração central do Google Sign-In (client ID web + iOS).
///
/// No google_sign_in 7, [GoogleSignIn.instance] precisa de `initialize`
/// exatamente uma vez antes de qualquer outra chamada. [ready] garante isso
/// e permite tentar de novo se a inicialização falhar.
class GoogleSignInGateway {
  GoogleSignInGateway._();

  static Future<GoogleSignIn>? _ready;

  static Future<GoogleSignIn> ready() {
    return _ready ??= _initialize().catchError((Object error) {
      _ready = null;
      throw error;
    });
  }

  static Future<GoogleSignIn> _initialize() async {
    final signIn = GoogleSignIn.instance;
    await signIn.initialize(
      clientId: (!kIsWeb && Platform.isIOS)
          ? AuthOAuthConfig.googleIosClientId
          : null,
      serverClientId: AuthOAuthConfig.googleWebClientId,
    );
    return signIn;
  }
}
