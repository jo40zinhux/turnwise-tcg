import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnwise_tcg/core/theme/app_theme.dart';
import 'package:turnwise_tcg/features/auth/providers/auth_providers.dart';
import 'package:turnwise_tcg/features/games/domain/game_summary.dart';
import 'package:turnwise_tcg/features/home/presentation/widgets/all_games_section.dart';

import '../../support/l10n_test_helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('long press on catalog card opens learn hub route',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'home_carousel_scroll_hint_seen': true});
    final prefs = await SharedPreferences.getInstance();

    const games = [
      GameSummary(
        id: 'pokemon',
        name: 'Pokémon TCG',
        iconCode: 'catching_pokemon',
        accent: '#FFCB05',
      ),
    ];

    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => Scaffold(
            body: AllGamesSection(
              games: games,
              onGameTap: (_) {},
              onGameLearn: (gameId) => context
                  .pushNamed('learnGame', pathParameters: {'gameId': gameId}),
            ),
          ),
          routes: [
            GoRoute(
              path: 'learn/:gameId',
              name: 'learnGame',
              builder: (context, state) => Scaffold(
                body: Text('Learn ${state.pathParameters['gameId']}'),
              ),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp.router(
          theme: AppTheme.darkTheme,
          localizationsDelegates: testLocalizationsDelegates,
          supportedLocales: testSupportedLocales,
          locale: testLocale,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.longPress(find.text('Pokémon TCG'));
    await tester.pumpAndSettle();

    expect(find.text('Learn pokemon'), findsOneWidget);
  });
}
