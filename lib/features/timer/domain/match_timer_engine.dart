import 'match_timer_state.dart';
import 'timer_config.dart';
import 'timer_profile.dart';

/// Regras do timer. Todas as operações recebem o "agora" do relógio de
/// parede, então o resultado não depende de quantos ticks aconteceram.
class MatchTimerEngine {
  const MatchTimerEngine();

  /// Atualiza o "agora" observado. Se a rodada acabou (inclusive enquanto o
  /// app estava em segundo plano), para o timer no fim da rodada.
  MatchTimerState observe(MatchTimerState state, DateTime now) {
    final observed = state.copyWith(observedAt: now);
    if (!observed.isRunning || !observed.isRoundExpired) return observed;
    return _stop(observed, now, bankedSeconds: observed.roundDurationSeconds);
  }

  MatchTimerState togglePause(MatchTimerState state, DateTime now) {
    final current = observe(state, now);
    if (current.isBo3SeriesComplete || current.isRoundExpired) return current;
    if (current.isRunning) return _stop(current, now);
    return current.copyWith(runningSince: now);
  }

  MatchTimerState resetRound(MatchTimerState state, DateTime now) {
    return state.copyWith(
      bankedSeconds: 0,
      runningSince: now,
      observedAt: now,
    );
  }

  MatchTimerState recordPlayerGameWin(MatchTimerState state, DateTime now) {
    if (state.profile != TimerProfile.bo3 || state.isBo3SeriesComplete) {
      return state;
    }
    return _afterBo3Game(
      state,
      now,
      state.playerGamesWon + 1,
      state.opponentGamesWon,
    );
  }

  MatchTimerState recordOpponentGameWin(MatchTimerState state, DateTime now) {
    if (state.profile != TimerProfile.bo3 || state.isBo3SeriesComplete) {
      return state;
    }
    return _afterBo3Game(
      state,
      now,
      state.playerGamesWon,
      state.opponentGamesWon + 1,
    );
  }

  MatchTimerState _afterBo3Game(
    MatchTimerState state,
    DateTime now,
    int playerWins,
    int opponentWins,
  ) {
    final seriesDone = playerWins >= TimerConfig.gamesToWinBo3 ||
        opponentWins >= TimerConfig.gamesToWinBo3;
    final withScore = state.copyWith(
      playerGamesWon: playerWins,
      opponentGamesWon: opponentWins,
    );

    if (seriesDone) return _stop(withScore, now);

    return withScore.copyWith(
      currentBo3Game: state.currentBo3Game + 1,
      bankedSeconds: 0,
      runningSince: now,
      observedAt: now,
    );
  }

  /// Congela o tempo decorrido em [bankedSeconds] e pausa.
  MatchTimerState _stop(
    MatchTimerState state,
    DateTime now, {
    int? bankedSeconds,
  }) {
    return state.copyWith(
      bankedSeconds: bankedSeconds ?? state.elapsedAt(now),
      clearRunningSince: true,
      observedAt: now,
    );
  }
}
