import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../auth/providers/auth_providers.dart';
import '../../../match_history/presentation/providers/match_history_providers.dart';

/// Se o convidado já dispensou o convite para vincular conta na Home.
/// Fica salvo por `uid`: um novo convidado volta a ver o convite.
class GuestLinkBannerDismissedNotifier extends StateNotifier<bool> {
  final SharedPreferences _prefs;
  final String _key;

  GuestLinkBannerDismissedNotifier(this._prefs, String userId)
      : _key = 'home.guest_link_banner_dismissed.$userId',
        super(_prefs.getBool('home.guest_link_banner_dismissed.$userId') ??
            false);

  Future<void> dismiss() async {
    state = true;
    await _prefs.setBool(_key, true);
  }

  /// Limpa a marca quando o convidado deixa de existir.
  Future<void> forget() async {
    await _prefs.remove(_key);
  }
}

final guestLinkBannerDismissedProvider = StateNotifierProvider.family<
    GuestLinkBannerDismissedNotifier, bool, String>((ref, userId) {
  return GuestLinkBannerDismissedNotifier(
    ref.watch(sharedPreferencesProvider),
    userId,
  );
});

/// Mostra o convite na Home para o convidado que já tem pelo menos uma
/// partida (antes disso não há progresso a perder) e ainda não o dispensou.
final showGuestLinkBannerProvider = Provider<bool>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null || !ref.watch(isGuestProvider)) return false;
  if (ref.watch(guestLinkBannerDismissedProvider(userId))) return false;
  final matchCount = ref.watch(matchHistoryCountProvider).value ?? 0;
  return matchCount > 0;
});
