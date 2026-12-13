import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../../core/utils/clock.dart';
import '../../../match/presentation/services/match_session_persist_coordinator.dart';
import '../../domain/match_timer_engine.dart';
import '../../domain/match_timer_state.dart';
import '../../domain/timer_profile.dart';

final matchTimerEngineProvider = Provider<MatchTimerEngine>((ref) {
  return const MatchTimerEngine();
});

/// Timer da partida. O tempo vem do relógio ([Clock]); o tick periódico só
/// atualiza o "agora" para redesenhar. Por isso o timer continua certo com o
/// app em segundo plano, com a tela bloqueada ou após reabrir a sessão.
class MatchTimerNotifier extends StateNotifier<MatchTimerState?> {
  static const _redrawInterval = Duration(seconds: 1);

  final String gameId;
  final MatchTimerEngine _engine;
  final MatchSessionPersistCoordinator _sessionPersist;
  final Clock _clock;

  Timer? _redrawTimer;

  MatchTimerNotifier({
    required this.gameId,
    required MatchTimerEngine engine,
    required MatchSessionPersistCoordinator sessionPersist,
    required Clock clock,
  })  : _engine = engine,
        _sessionPersist = sessionPersist,
        _clock = clock,
        super(null) {
    _restoreFromSession();
  }

  void _restoreFromSession() {
    final session = _sessionPersist.snapshot;
    if (session == null || session.gameId != gameId) return;
    final profile = session.timerProfile;
    if (profile == null) return;

    final now = _clock();
    final restored = MatchTimerState.fromSessionFields(
      profile: profile,
      isRunning: session.timerIsRunning,
      elapsedSeconds: session.timerElapsedSeconds,
      runningSince: session.timerRunningSince,
      playerGamesWon: session.bo3PlayerWins,
      opponentGamesWon: session.bo3OpponentWins,
      currentBo3Game: session.bo3CurrentGame,
      now: now,
    );
    _apply(_engine.observe(restored, now), persist: restored.isRunning);
  }

  void setProfile(TimerProfile profile) {
    _apply(MatchTimerState.initial(profile, _clock()), persist: true);
  }

  void togglePause() => _transition(_engine.togglePause);

  void resetRound() => _transition(_engine.resetRound);

  void recordPlayerGameWin() => _transition(_engine.recordPlayerGameWin);

  void recordOpponentGameWin() => _transition(_engine.recordOpponentGameWin);

  void _transition(
    MatchTimerState Function(MatchTimerState state, DateTime now) action,
  ) {
    final current = state;
    if (current == null) return;
    _apply(action(current, _clock()), persist: true);
  }

  /// Publica o estado, liga/desliga o redesenho e persiste quando pedido.
  void _apply(MatchTimerState next, {required bool persist}) {
    state = next;
    if (next.isRunning) {
      _startRedraw();
    } else {
      _stopRedraw();
    }
    if (persist) _persistTimerToSession();
  }

  void _onRedraw() {
    final current = state;
    if (current == null || !current.isRunning) return;

    final next = _engine.observe(current, _clock());
    // A rodada acabou: o estado parou sozinho e precisa ser salvo.
    _apply(next, persist: !next.isRunning);
  }

  void _startRedraw() {
    if (_redrawTimer != null) return;
    _redrawTimer = Timer.periodic(_redrawInterval, (_) => _onRedraw());
  }

  void _stopRedraw() {
    _redrawTimer?.cancel();
    _redrawTimer = null;
  }

  void _persistTimerToSession() {
    final timerState = state;
    if (timerState == null || _sessionPersist.isAbandoned) return;

    _sessionPersist.update(
      (session) => session.copyWith(
        startedAt: session.startedAt ?? _clock(),
        timerProfile: timerState.profile,
        timerElapsedSeconds: timerState.bankedSeconds,
        timerRemainingSeconds: timerState.remainingSeconds,
        timerIsRunning: timerState.isRunning,
        timerRunningSince: timerState.runningSince,
        clearTimerRunningSince: !timerState.isRunning,
        bo3PlayerWins: timerState.playerGamesWon,
        bo3OpponentWins: timerState.opponentGamesWon,
        bo3CurrentGame: timerState.currentBo3Game,
      ),
    );
    _sessionPersist.flushNow();
  }

  @override
  void dispose() {
    _stopRedraw();
    super.dispose();
  }
}

final matchTimerProvider =
    StateNotifierProvider.family<MatchTimerNotifier, MatchTimerState?, String>(
  (ref, gameId) {
    return MatchTimerNotifier(
      gameId: gameId,
      engine: ref.watch(matchTimerEngineProvider),
      sessionPersist: ref.read(matchSessionPersistCoordinatorProvider(gameId)),
      clock: ref.watch(clockProvider),
    );
  },
);
