import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:turnwise_tcg/core/storage/user_scoped_box_name.dart';
import 'package:turnwise_tcg/features/achievements/data/hive_achievements_datasource.dart';
import 'package:turnwise_tcg/features/achievements/presentation/providers/achievements_providers.dart';
import 'package:turnwise_tcg/features/auth/providers/auth_providers.dart';
import 'package:turnwise_tcg/features/match_history/data/hive_initializer.dart';
import 'package:turnwise_tcg/features/match_history/data/hive_match_history_datasource.dart';
import 'package:turnwise_tcg/features/match_history/domain/match_outcome.dart';
import 'package:turnwise_tcg/features/match_history/domain/match_record.dart';
import 'package:turnwise_tcg/features/match_history/presentation/providers/match_history_providers.dart';

MatchRecord _record(String id) {
  final endedAt = DateTime.parse('2026-12-12T20:00:00.000');
  return MatchRecord(
    id: id,
    gameId: 'pokemon',
    startedAt: endedAt.subtract(const Duration(minutes: 30)),
    endedAt: endedAt,
    outcome: MatchOutcome.playerWin,
    updatedAt: endedAt,
  );
}

void main() {
  group('userScopedBoxName', () {
    test('gives each user a different lowercase box', () {
      final a = userScopedBoxName('match_history', 'userA');
      final b = userScopedBoxName('match_history', 'userB');

      expect(a, isNot(b));
      expect(a, a.toLowerCase());
      expect(a, startsWith('match_history_'));
    });

    test('uids that differ only in case do not share a box', () {
      expect(
        userScopedBoxName('match_history', 'AbC'),
        isNot(userScopedBoxName('match_history', 'abc')),
      );
    });

    test('is stable for the same user', () {
      expect(
        userScopedBoxName('achievements', 'uid-1'),
        userScopedBoxName('achievements', 'uid-1'),
      );
    });

    test('signed out never reuses an account box or the legacy box', () {
      final signedOut = userScopedBoxName('match_history', null);

      expect(signedOut, 'match_history_signed_out');
      expect(signedOut, isNot(HiveMatchHistoryDataSource.legacyBoxName));
    });
  });

  group('Hive storage per user', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('turnwise_hive_user');
      Hive.init(tempDir.path);
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) await tempDir.delete(recursive: true);
    });

    test('one account does not see the other account matches', () async {
      final userA = HiveMatchHistoryDataSource.forUser('user-a');
      final userB = HiveMatchHistoryDataSource.forUser('user-b');

      await userA.upsert(_record('match-of-a'));

      expect((await userA.getAll()).map((r) => r.id), ['match-of-a']);
      expect(await userB.getAll(), isEmpty);
    });

    test('discardLegacySharedBoxes drops only the old shared boxes', () async {
      final legacy = HiveMatchHistoryDataSource(
        boxName: HiveMatchHistoryDataSource.legacyBoxName,
      );
      await legacy.upsert(_record('shared'));
      final legacyAchievements = await Hive.openBox<String>(
        HiveAchievementsDataSource.legacyBoxName,
      );
      await legacyAchievements.put('first_match', '{}');
      final userA = HiveMatchHistoryDataSource.forUser('user-a');
      await userA.upsert(_record('kept'));

      await HiveInitializer.discardLegacySharedBoxes();

      final reopened = HiveMatchHistoryDataSource(
        boxName: HiveMatchHistoryDataSource.legacyBoxName,
      );
      expect(await reopened.getAll(), isEmpty);
      final achievementsBox = await Hive.openBox<String>(
        HiveAchievementsDataSource.legacyBoxName,
      );
      expect(achievementsBox.isEmpty, isTrue);
      expect((await userA.getAll()).map((r) => r.id), ['kept']);
    });
  });

  group('providers follow the signed-in account', () {
    test('switching account switches the local boxes', () {
      final uid = StateProvider<String?>((ref) => 'user-a');
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWith((ref) => ref.watch(uid)),
        ],
      );
      addTearDown(container.dispose);

      final historyA = container.read(hiveMatchHistoryDataSourceProvider);
      final achievementsA = container.read(hiveAchievementsDataSourceProvider);

      container.read(uid.notifier).state = 'user-b';

      final historyB = container.read(hiveMatchHistoryDataSourceProvider);
      final achievementsB = container.read(hiveAchievementsDataSourceProvider);

      expect(historyA.boxName, userScopedBoxName('match_history', 'user-a'));
      expect(historyB.boxName, userScopedBoxName('match_history', 'user-b'));
      expect(achievementsB.boxName, isNot(achievementsA.boxName));
    });
  });
}
