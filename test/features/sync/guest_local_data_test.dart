import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:turnwise_tcg/features/achievements/data/hive_achievements_datasource.dart';
import 'package:turnwise_tcg/features/achievements/domain/user_achievement.dart';
import 'package:turnwise_tcg/features/match_history/data/hive_match_history_datasource.dart';
import 'package:turnwise_tcg/features/match_history/domain/match_outcome.dart';
import 'package:turnwise_tcg/features/match_history/domain/match_record.dart';
import 'package:turnwise_tcg/features/match_history/domain/sync_status.dart';
import 'package:turnwise_tcg/features/sync/data/guest_local_data.dart';

MatchRecord _record(String id, {SyncStatus status = SyncStatus.synced}) {
  final endedAt = DateTime.parse('2026-12-12T20:00:00.000');
  return MatchRecord(
    id: id,
    gameId: 'pokemon',
    startedAt: endedAt.subtract(const Duration(minutes: 30)),
    endedAt: endedAt,
    outcome: MatchOutcome.playerWin,
    updatedAt: endedAt,
    syncStatus: status,
  );
}

void main() {
  late Directory tempDir;
  final data = GuestLocalData();

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('turnwise_guest_data');
    Hive.init(tempDir.path);
  });

  tearDown(() async {
    await Hive.close();
    if (tempDir.existsSync()) await tempDir.delete(recursive: true);
  });

  test('matchCount counts only that user matches', () async {
    await HiveMatchHistoryDataSource.forUser('guest').upsert(_record('g1'));
    await HiveMatchHistoryDataSource.forUser('guest').upsert(_record('g2'));
    await HiveMatchHistoryDataSource.forUser('other').upsert(_record('o1'));

    expect(await data.matchCount('guest'), 2);
  });

  test('mergeInto copies guest matches as pending and clears the guest',
      () async {
    final guest = HiveMatchHistoryDataSource.forUser('guest');
    await guest.upsert(_record('g1'));
    await guest.upsert(_record('g2'));
    await HiveAchievementsDataSource.forUser('guest').upsert(
      UserAchievement(achievementId: 'first_match', unlockedAt: DateTime(2026)),
    );

    final copied = await data.mergeInto(guestUserId: 'guest', toUserId: 'acc');

    final account = await HiveMatchHistoryDataSource.forUser('acc').getAll();
    expect(copied, 2);
    expect(account.map((r) => r.id).toSet(), {'g1', 'g2'});
    expect(account.every((r) => r.syncStatus == SyncStatus.pending), isTrue);
    expect(await HiveMatchHistoryDataSource.forUser('guest').getAll(), isEmpty);
    expect(
      await HiveAchievementsDataSource.forUser('guest').getAll(),
      isEmpty,
    );
  });

  test('mergeInto keeps matches the account already has', () async {
    await HiveMatchHistoryDataSource.forUser('guest').upsert(_record('same'));
    await HiveMatchHistoryDataSource.forUser('acc').upsert(_record('same'));

    final copied = await data.mergeInto(guestUserId: 'guest', toUserId: 'acc');

    final account = await HiveMatchHistoryDataSource.forUser('acc').getAll();
    expect(copied, 0);
    expect(account.single.syncStatus, SyncStatus.synced);
  });

  test('discard removes only the guest data', () async {
    await HiveMatchHistoryDataSource.forUser('guest').upsert(_record('g1'));
    await HiveMatchHistoryDataSource.forUser('acc').upsert(_record('a1'));

    await data.discard('guest');

    expect(await data.matchCount('guest'), 0);
    expect(await data.matchCount('acc'), 1);
  });
}
