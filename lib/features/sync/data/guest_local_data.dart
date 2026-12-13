import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../achievements/data/hive_achievements_datasource.dart';
import '../../match_history/data/hive_match_history_datasource.dart';
import '../../match_history/domain/sync_status.dart';

/// Operações sobre os dados locais (Hive) de um convidado quando ele deixa de
/// existir: levar as partidas para outra conta ou apagar tudo.
class GuestLocalData {
  final HiveMatchHistoryDataSource Function(String userId) _historyFor;
  final HiveAchievementsDataSource Function(String userId) _achievementsFor;

  GuestLocalData({
    HiveMatchHistoryDataSource Function(String userId)? historyFor,
    HiveAchievementsDataSource Function(String userId)? achievementsFor,
  })  : _historyFor = historyFor ?? HiveMatchHistoryDataSource.forUser,
        _achievementsFor =
            achievementsFor ?? HiveAchievementsDataSource.forUser;

  Future<int> matchCount(String userId) => _historyFor(userId).count();

  /// Copia as partidas do convidado para a conta [toUserId], marcadas como
  /// pendentes para subirem para a nuvem dela, e apaga os dados do convidado.
  /// Partidas que a conta já tem não são sobrescritas. As conquistas não são
  /// copiadas: são recalculadas a partir do histórico juntado.
  Future<int> mergeInto({
    required String guestUserId,
    required String toUserId,
  }) async {
    final target = _historyFor(toUserId);
    final existingIds = (await target.getAll()).map((r) => r.id).toSet();
    var copied = 0;

    for (final record in await _historyFor(guestUserId).getAll()) {
      if (existingIds.contains(record.id)) continue;
      await target.upsert(record.copyWith(syncStatus: SyncStatus.pending));
      copied++;
    }

    await discard(guestUserId);
    return copied;
  }

  /// Apaga do aparelho o histórico e as conquistas do convidado.
  Future<void> discard(String userId) async {
    for (final name in [
      _historyFor(userId).boxName,
      _achievementsFor(userId).boxName,
    ]) {
      try {
        await Hive.deleteBoxFromDisk(name);
      } catch (error) {
        debugPrint('Falha ao apagar caixa do convidado $name: $error');
      }
    }
  }
}
