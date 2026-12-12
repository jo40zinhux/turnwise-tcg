import '../../../../core/platform/screen_wakelock.dart';

/// Mantém a tela ligada enquanto a tela de partida está aberta, seguindo a
/// preferência do usuário. Só fala com a plataforma quando o estado muda.
class MatchWakelockController {
  final ScreenWakelock _wakelock;
  bool _held = false;

  MatchWakelockController(this._wakelock);

  bool get isHeld => _held;

  /// Liga ou desliga conforme a preferência atual.
  Future<void> sync({required bool keepAwake}) async {
    if (keepAwake == _held) return;
    _held = keepAwake;
    if (keepAwake) {
      await _wakelock.enable();
      return;
    }
    await _wakelock.disable();
  }

  /// Ao sair da partida: devolve o controle da tela ao sistema.
  Future<void> release() => sync(keepAwake: false);
}
