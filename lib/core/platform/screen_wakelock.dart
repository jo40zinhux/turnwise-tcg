import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Abstração fina sobre o wakelock da plataforma, para que a lógica de
/// "manter a tela ligada" seja testável sem canais de plataforma.
abstract class ScreenWakelock {
  Future<void> enable();
  Future<void> disable();
}

class WakelockPlusScreenWakelock implements ScreenWakelock {
  const WakelockPlusScreenWakelock();

  @override
  Future<void> enable() => _run(WakelockPlus.enable);

  @override
  Future<void> disable() => _run(WakelockPlus.disable);

  /// Falhar ao segurar a tela nunca deve derrubar a partida.
  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e, stack) {
      debugPrint('Wakelock call failed: $e\n$stack');
    }
  }
}

final screenWakelockProvider = Provider<ScreenWakelock>((ref) {
  return const WakelockPlusScreenWakelock();
});
