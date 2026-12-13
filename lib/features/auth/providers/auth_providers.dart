import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/firebase_auth_repository.dart';
import '../domain/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepository();
});

final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});

/// Usuário atual, avisando também quando o convidado vincula uma conta.
/// Use para a interface do convidado; o roteador continua em
/// [authStateProvider] para não ser recriado nesse momento.
final authUserProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).userChanges();
});

/// `true` enquanto a conta atual for de convidado (anônima).
final isGuestProvider = Provider<bool>((ref) {
  return ref.watch(authUserProvider).value?.isAnonymous ?? false;
});

/// `uid` da conta atual; `null` sem login. Dados locais por usuário dependem
/// dele, então trocar de conta recria essas fontes.
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.watch(authStateProvider).value?.uid;
});

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

class OnboardingStateNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  OnboardingStateNotifier(this._prefs)
      : super(_prefs.getBool('hasCompletedOnboarding') ?? false);

  Future<void> completeOnboarding() async {
    await _prefs.setBool('hasCompletedOnboarding', true);
    state = true;
  }
}

final onboardingStateProvider =
    StateNotifierProvider<OnboardingStateNotifier, bool>((ref) {
  return OnboardingStateNotifier(ref.watch(sharedPreferencesProvider));
});
