import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../achievements/presentation/providers/achievements_providers.dart';
import '../../../home/presentation/providers/guest_link_banner_provider.dart';
import '../../../home/presentation/providers/home_dashboard_providers.dart';
import '../../../match_history/presentation/providers/match_history_providers.dart';
import '../../../stats/presentation/providers/match_stats_providers.dart';
import '../../../sync/presentation/providers/cloud_sync_providers.dart';
import '../../domain/auth_result.dart';
import '../../providers/auth_providers.dart';
import '../auth_failure_l10n.dart';
import '../widgets/guest_account_dialogs.dart';

/// Ações da conta de convidado: vincular Google/Apple (incluindo quando a
/// conta já existe) e sair apagando os dados.
///
/// Usa o [ProviderContainer] do app, não o `ref` da tela: trocar de conta
/// recria o roteador e a tela que começou a ação deixa de existir no meio.
class GuestAccountActions {
  final ProviderContainer _container;
  final ScaffoldMessengerState _messenger;
  final AppLocalizations _l10n;
  final Color _errorColor;

  GuestAccountActions._(
    this._container,
    this._messenger,
    this._l10n,
    this._errorColor,
  );

  factory GuestAccountActions.of(BuildContext context) {
    return GuestAccountActions._(
      ProviderScope.containerOf(context, listen: false),
      ScaffoldMessenger.of(context),
      context.l10n,
      Theme.of(context).colorScheme.error,
    );
  }

  /// Abre o sheet de provedores e vincula a conta escolhida.
  Future<void> link(BuildContext context) async {
    final provider = await showLinkAccountSheet(context);
    if (provider == null) return;

    final auth = _container.read(authRepositoryProvider);
    final result = switch (provider) {
      LinkProvider.google => await auth.signInWithGoogle(),
      LinkProvider.apple => await auth.signInWithApple(),
    };

    if (result.isSuccess) {
      _show(_l10n.guestLinkSuccess);
      return;
    }
    if (result.isCancelled) return;

    if (result.existingAccountPending && context.mounted) {
      await _switchToExistingAccount(context);
      return;
    }
    _showFailure(result);
  }

  /// Saída do convidado: avisa a perda dos dados e oferece vincular antes.
  Future<void> signOut(BuildContext context) async {
    final guestId = _container.read(currentUserIdProvider);
    if (guestId == null) return;

    final guestData = _container.read(guestLocalDataProvider);
    final count = await guestData.matchCount(guestId);
    if (!context.mounted) return;

    final choice = await showGuestSignOutDialog(context, matchCount: count);
    if (choice == null || !context.mounted) return;
    if (choice == GuestSignOutChoice.link) {
      await link(context);
      return;
    }

    // Apaga primeiro o usuário: se falhar, nada local é perdido.
    final deleted =
        await _container.read(authRepositoryProvider).deleteGuestAccount();
    if (!deleted.isSuccess) {
      _show(_l10n.guestSignOutFailed, isError: true);
      return;
    }
    await guestData.discard(guestId);
    await _container
        .read(guestLinkBannerDismissedProvider(guestId).notifier)
        .forget();
  }

  Future<void> _switchToExistingAccount(BuildContext context) async {
    final auth = _container.read(authRepositoryProvider);
    final guestId = _container.read(currentUserIdProvider);
    final guestData = _container.read(guestLocalDataProvider);
    final count = guestId == null ? 0 : await guestData.matchCount(guestId);

    // Sem partidas não há o que levar: entra direto na conta existente.
    // Sem tela para perguntar, não decide pelo usuário: mantém o convidado.
    final choice = count == 0
        ? ExistingAccountChoice.discard
        : context.mounted
            ? await showExistingAccountDialog(context, matchCount: count)
            : null;
    if (choice == null) {
      auth.discardPendingCredential();
      return;
    }

    final switched = await auth.switchToExistingAccount();
    final accountId = switched.userId;
    if (!switched.isSuccess || accountId == null) {
      _showFailure(switched);
      return;
    }

    var copied = 0;
    if (guestId != null) {
      copied = choice == ExistingAccountChoice.merge
          ? await guestData.mergeInto(guestUserId: guestId, toUserId: accountId)
          : await guestData.discard(guestId).then((_) => 0);
    }

    await _afterAccountSwitch(accountId);
    _show(
      copied > 0
          ? _l10n.guestSwitchedMerged(copied)
          : _l10n.guestSwitchedAccount,
    );
  }

  /// Depois de entrar na conta existente: espera os providers passarem para
  /// ela, sobe as partidas levadas e recalcula as conquistas.
  Future<void> _afterAccountSwitch(String accountId) async {
    await _waitForCurrentUser(accountId);

    await _container.read(cloudSyncSessionProvider.notifier).resync(accountId);
    final records =
        await _container.read(matchHistoryRepositoryProvider).getAllRecords();
    await _container
        .read(evaluateAchievementsUseCaseProvider)
        .execute(matchRecords: records);

    _container
      ..invalidate(recentMatchHistoryProvider)
      ..invalidate(matchHistoryCountProvider)
      ..invalidate(matchStatsProvider)
      ..invalidate(achievementProgressListProvider)
      ..invalidate(recentGamesProvider);
  }

  Future<void> _waitForCurrentUser(String userId) async {
    if (_container.read(currentUserIdProvider) == userId) return;
    final reached = Completer<void>();
    final sub = _container.listen<String?>(currentUserIdProvider, (_, next) {
      if (next == userId && !reached.isCompleted) reached.complete();
    });
    try {
      await reached.future.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      debugPrint('Conta $userId não ficou ativa a tempo; seguindo assim.');
    } finally {
      sub.close();
    }
  }

  void _showFailure(AuthResult result) {
    final message =
        result.failure?.message(_l10n, errorCode: result.errorCode) ??
            _l10n.authErrorGeneric;
    _show(message, isError: true);
  }

  void _show(String message, {bool isError = false}) {
    _messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? _errorColor : null,
      ),
    );
  }
}
