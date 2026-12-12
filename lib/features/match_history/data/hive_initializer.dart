import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../achievements/data/hive_achievements_datasource.dart';
import 'hive_match_history_datasource.dart';

/// Inicializa o Hive. As caixas são por usuário e abertas sob demanda.
class HiveInitializer {
  static Future<void> init() async {
    await Hive.initFlutter();
    await discardLegacySharedBoxes();
  }

  /// Apaga as caixas antigas, compartilhadas entre contas. O que já foi
  /// sincronizado volta da nuvem para a caixa do dono certo; partidas que
  /// nunca foram enviadas são descartadas (decisão de produto).
  static Future<void> discardLegacySharedBoxes() async {
    for (final name in const [
      HiveMatchHistoryDataSource.legacyBoxName,
      HiveAchievementsDataSource.legacyBoxName,
    ]) {
      try {
        await Hive.deleteBoxFromDisk(name);
      } catch (error) {
        debugPrint('Falha ao apagar caixa antiga $name: $error');
      }
    }
  }
}
