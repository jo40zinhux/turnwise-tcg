import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnwise_tcg/features/auth/domain/auth_result.dart';
import 'package:turnwise_tcg/features/auth/presentation/widgets/guest_account_dialogs.dart';
import 'package:turnwise_tcg/features/auth/providers/auth_providers.dart';
import 'package:turnwise_tcg/features/home/presentation/providers/guest_link_banner_provider.dart';
import 'package:turnwise_tcg/features/home/presentation/widgets/guest_link_banner.dart';
import 'package:turnwise_tcg/features/match_history/presentation/providers/match_history_providers.dart';

import '../../support/l10n_test_helpers.dart';

Widget _app(Widget child) {
  return MaterialApp(
    localizationsDelegates: testLocalizationsDelegates,
    supportedLocales: testSupportedLocales,
    locale: testLocale,
    home: Scaffold(body: child),
  );
}

void main() {
  test('existingAccountPending is false unless the repository sets it', () {
    expect(
      const AuthResult.failure(AuthFailure.credentialInUse)
          .existingAccountPending,
      isFalse,
    );
    expect(
      const AuthResult.failure(
        AuthFailure.credentialInUse,
        existingAccountPending: true,
      ).existingAccountPending,
      isTrue,
    );
  });

  group('showGuestLinkBannerProvider', () {
    late SharedPreferences prefs;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
    });

    Future<ProviderContainer> containerFor({
      required bool isGuest,
      required int matches,
    }) async {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserIdProvider.overrideWithValue('guest-1'),
          isGuestProvider.overrideWithValue(isGuest),
          matchHistoryCountProvider.overrideWith((ref) async => matches),
        ],
      );
      addTearDown(container.dispose);
      await container.read(matchHistoryCountProvider.future);
      return container;
    }

    test('hidden for a guest without matches', () async {
      final container = await containerFor(isGuest: true, matches: 0);
      expect(container.read(showGuestLinkBannerProvider), isFalse);
    });

    test('shown for a guest after the first match', () async {
      final container = await containerFor(isGuest: true, matches: 1);
      expect(container.read(showGuestLinkBannerProvider), isTrue);
    });

    test('hidden for a linked account', () async {
      final container = await containerFor(isGuest: false, matches: 5);
      expect(container.read(showGuestLinkBannerProvider), isFalse);
    });

    test('stays hidden after dismiss, per guest', () async {
      final container = await containerFor(isGuest: true, matches: 3);
      await container
          .read(guestLinkBannerDismissedProvider('guest-1').notifier)
          .dismiss();

      expect(container.read(showGuestLinkBannerProvider), isFalse);
      expect(
        prefs.getBool('home.guest_link_banner_dismissed.guest-1'),
        isTrue,
      );
      expect(
          container.read(guestLinkBannerDismissedProvider('guest-2')), isFalse);
    });
  });

  testWidgets('GuestLinkBanner shows the count and calls back', (
    tester,
  ) async {
    var linked = 0;
    var dismissed = 0;
    await tester.pumpWidget(
      _app(
        GuestLinkBanner(
          matchCount: 3,
          onLink: () => linked++,
          onDismiss: () => dismissed++,
        ),
      ),
    );

    expect(find.text(testL10n.guestBannerTitle), findsOneWidget);
    expect(find.text(testL10n.guestBannerMessage(3)), findsOneWidget);

    await tester.tap(find.text(testL10n.guestLinkAccount));
    await tester.tap(find.byTooltip(testL10n.guestBannerDismiss));
    expect(linked, 1);
    expect(dismissed, 1);
  });

  testWidgets('guest sign-out dialog offers link first and sign out', (
    tester,
  ) async {
    GuestSignOutChoice? choice;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              choice = await showGuestSignOutDialog(context, matchCount: 2);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.guestSignOutMessage(2)), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, testL10n.guestLinkAccount),
      findsOneWidget,
    );

    await tester.tap(find.text(testL10n.guestSignOutConfirm));
    await tester.pumpAndSettle();
    expect(choice, GuestSignOutChoice.signOut);
  });

  testWidgets('existing account dialog returns the merge choice', (
    tester,
  ) async {
    ExistingAccountChoice? choice;
    var closed = false;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              choice = await showExistingAccountDialog(context, matchCount: 4);
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text(testL10n.guestExistingMessage(4)), findsOneWidget);

    await tester.tap(find.text(testL10n.guestExistingMerge));
    await tester.pumpAndSettle();
    expect(closed, isTrue);
    expect(choice, ExistingAccountChoice.merge);
  });
}
