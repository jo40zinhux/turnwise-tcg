import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnwise_tcg/features/achievements/domain/achievement_definition.dart';
import 'package:turnwise_tcg/features/achievements/domain/evaluate_achievements_use_case.dart';
import 'package:turnwise_tcg/features/achievements/presentation/providers/achievements_providers.dart';
import 'package:turnwise_tcg/features/auth/domain/auth_repository.dart';
import 'package:turnwise_tcg/features/auth/domain/auth_result.dart';
import 'package:turnwise_tcg/features/auth/presentation/services/guest_account_actions.dart';
import 'package:turnwise_tcg/features/auth/providers/auth_providers.dart';
import 'package:turnwise_tcg/features/match_history/domain/match_history_repository.dart';
import 'package:turnwise_tcg/features/match_history/domain/match_record.dart';
import 'package:turnwise_tcg/features/match_history/presentation/providers/match_history_providers.dart';
import 'package:turnwise_tcg/features/sync/data/guest_local_data.dart';
import 'package:turnwise_tcg/features/sync/presentation/providers/cloud_sync_providers.dart';

import '../../support/l10n_test_helpers.dart';

final _uid = StateProvider<String?>((ref) => 'guest');

class _FakeAuth implements AuthRepository {
  final calls = <String>[];
  AuthResult googleResult = const AuthResult.success(userId: 'guest');
  AuthResult deleteResult = const AuthResult.success(userId: 'guest');
  void Function()? onSwitch;

  @override
  Future<AuthResult> signInWithGoogle() async {
    calls.add('google');
    return googleResult;
  }

  @override
  Future<AuthResult> switchToExistingAccount() async {
    calls.add('switch');
    onSwitch?.call();
    return const AuthResult.success(userId: 'acc');
  }

  @override
  void discardPendingCredential() => calls.add('discardCredential');

  @override
  Future<AuthResult> deleteGuestAccount() async {
    calls.add('deleteGuest');
    return deleteResult;
  }

  @override
  Future<AuthResult> signInWithApple() async => const AuthResult.cancelled();

  @override
  Future<AuthResult> signInAnonymously() async => const AuthResult.success();

  @override
  Future<void> signOut() async {}

  @override
  Stream<AuthUser?> authStateChanges() => const Stream.empty();

  @override
  Stream<AuthUser?> userChanges() => const Stream.empty();
}

class _FakeGuestData extends GuestLocalData {
  final calls = <String>[];
  int count;

  _FakeGuestData(this.count);

  @override
  Future<int> matchCount(String userId) async => count;

  @override
  Future<int> mergeInto({
    required String guestUserId,
    required String toUserId,
  }) async {
    calls.add('merge:$guestUserId->$toUserId');
    return count;
  }

  @override
  Future<void> discard(String userId) async => calls.add('discard:$userId');
}

class _FakeSync extends CloudSyncSessionNotifier {
  final resynced = <String>[];
  _FakeSync(super.ref);

  @override
  Future<void> resync(String userId) async => resynced.add(userId);
}

class _FakeHistory implements MatchHistoryRepository {
  @override
  Future<List<MatchRecord>> getAllRecords() async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeEvaluate implements EvaluateAchievementsUseCase {
  int runs = 0;

  @override
  Future<List<AchievementDefinition>> execute({
    required List<MatchRecord> matchRecords,
    DateTime? referenceTime,
  }) async {
    runs++;
    return const [];
  }
}

void main() {
  late _FakeAuth auth;
  late _FakeGuestData guestData;
  late _FakeEvaluate evaluate;
  late _FakeSync sync;
  late ProviderContainer container;

  Future<void> pumpAction(
    WidgetTester tester,
    Future<void> Function(GuestAccountActions a, BuildContext c) action,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        authRepositoryProvider.overrideWithValue(auth),
        currentUserIdProvider.overrideWith((ref) => ref.watch(_uid)),
        guestLocalDataProvider.overrideWithValue(guestData),
        cloudSyncSessionProvider.overrideWith((ref) => sync = _FakeSync(ref)),
        matchHistoryRepositoryProvider.overrideWithValue(_FakeHistory()),
        evaluateAchievementsUseCaseProvider.overrideWithValue(evaluate),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          localizationsDelegates: testLocalizationsDelegates,
          supportedLocales: testSupportedLocales,
          locale: testLocale,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () =>
                    action(GuestAccountActions.of(context), context),
                child: const Text('go'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
  }

  Future<void> pickGoogle(WidgetTester tester) async {
    await tester.tap(find.text(testL10n.guestLinkGoogle));
    await tester.pumpAndSettle();
  }

  setUp(() {
    auth = _FakeAuth();
    guestData = _FakeGuestData(3);
    evaluate = _FakeEvaluate();
  });

  testWidgets('linking keeps the guest data and confirms', (tester) async {
    await pumpAction(tester, (a, c) => a.link(c));
    await pickGoogle(tester);

    expect(auth.calls, ['google']);
    expect(guestData.calls, isEmpty);
    expect(find.text(testL10n.guestLinkSuccess), findsOneWidget);
  });

  group('account already exists', () {
    setUp(() {
      auth.googleResult = const AuthResult.failure(
        AuthFailure.credentialInUse,
        existingAccountPending: true,
      );
      auth.onSwitch = () => container.read(_uid.notifier).state = 'acc';
    });

    testWidgets('merge moves guest matches to the account', (tester) async {
      await pumpAction(tester, (a, c) => a.link(c));
      await pickGoogle(tester);
      expect(find.text(testL10n.guestExistingMessage(3)), findsOneWidget);

      await tester.tap(find.text(testL10n.guestExistingMerge));
      await tester.pumpAndSettle();

      expect(auth.calls, ['google', 'switch']);
      expect(guestData.calls, ['merge:guest->acc']);
      expect(sync.resynced, ['acc']);
      expect(evaluate.runs, 1);
      expect(find.text(testL10n.guestSwitchedMerged(3)), findsOneWidget);
    });

    testWidgets('not taking matches discards the guest', (tester) async {
      await pumpAction(tester, (a, c) => a.link(c));
      await pickGoogle(tester);
      await tester.tap(find.text(testL10n.guestExistingDiscard));
      await tester.pumpAndSettle();

      expect(auth.calls, ['google', 'switch']);
      expect(guestData.calls, ['discard:guest']);
      expect(find.text(testL10n.guestSwitchedAccount), findsOneWidget);
    });

    testWidgets('cancel keeps the guest as is', (tester) async {
      await pumpAction(tester, (a, c) => a.link(c));
      await pickGoogle(tester);
      await tester.tap(find.text(testL10n.commonCancel));
      await tester.pumpAndSettle();

      expect(auth.calls, ['google', 'discardCredential']);
      expect(guestData.calls, isEmpty);
    });

    testWidgets('guest without matches switches without asking', (
      tester,
    ) async {
      guestData.count = 0;
      await pumpAction(tester, (a, c) => a.link(c));
      await pickGoogle(tester);

      expect(find.text(testL10n.guestExistingTitle), findsNothing);
      expect(auth.calls, ['google', 'switch']);
      expect(guestData.calls, ['discard:guest']);
    });
  });

  group('guest sign out', () {
    testWidgets('deletes the guest user, then the local data', (tester) async {
      await pumpAction(tester, (a, c) => a.signOut(c));
      await tester.tap(find.text(testL10n.guestSignOutConfirm));
      await tester.pumpAndSettle();

      expect(auth.calls, ['deleteGuest']);
      expect(guestData.calls, ['discard:guest']);
    });

    testWidgets('keeps local data when deleting the user fails', (
      tester,
    ) async {
      auth.deleteResult = const AuthResult.failure(AuthFailure.network);
      await pumpAction(tester, (a, c) => a.signOut(c));
      await tester.tap(find.text(testL10n.guestSignOutConfirm));
      await tester.pumpAndSettle();

      expect(guestData.calls, isEmpty);
      expect(find.text(testL10n.guestSignOutFailed), findsOneWidget);
    });

    testWidgets('link from the sign-out dialog opens the providers', (
      tester,
    ) async {
      await pumpAction(tester, (a, c) => a.signOut(c));
      await tester.tap(find.text(testL10n.guestLinkAccount));
      await tester.pumpAndSettle();

      expect(find.text(testL10n.guestLinkGoogle), findsOneWidget);
      expect(auth.calls, isEmpty);
    });
  });
}
