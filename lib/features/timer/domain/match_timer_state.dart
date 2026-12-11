import 'timer_config.dart';
import 'timer_profile.dart';

/// Estado do timer da partida, baseado em relógio de parede.
///
/// O tempo decorrido não é contado por ticks: é [bankedSeconds] (acumulado
/// enquanto pausado/antes do trecho atual) mais o intervalo entre
/// [runningSince] e [observedAt]. Assim o timer continua certo mesmo com o
/// app em segundo plano ou fechado; o tick só atualiza [observedAt].
class MatchTimerState {
  final TimerProfile profile;

  /// Segundos acumulados antes do trecho em andamento.
  final int bankedSeconds;

  /// Instante em que o trecho atual começou; `null` = pausado/parado.
  final DateTime? runningSince;

  /// Último "agora" observado (usado pelos getters derivados).
  final DateTime observedAt;

  final int playerGamesWon;
  final int opponentGamesWon;
  final int currentBo3Game;

  const MatchTimerState({
    required this.profile,
    required this.observedAt,
    this.bankedSeconds = 0,
    this.runningSince,
    this.playerGamesWon = 0,
    this.opponentGamesWon = 0,
    this.currentBo3Game = 1,
  });

  factory MatchTimerState.initial(TimerProfile profile, DateTime now) {
    return MatchTimerState(
      profile: profile,
      observedAt: now,
      runningSince: now,
    );
  }

  bool get isRunning => runningSince != null;

  bool get isPaused => !isRunning;

  bool get isCountdown => TimerConfig.usesCountdown(profile);

  /// Duração da rodada em contagem regressiva; `null` no modo casual.
  int? get roundDurationSeconds => TimerConfig.initialRemainingSeconds(profile);

  int get elapsedSeconds => elapsedAt(observedAt);

  int elapsedAt(DateTime now) {
    final since = runningSince;
    if (since == null) return bankedSeconds;
    final running = now.difference(since).inSeconds;
    return bankedSeconds + (running < 0 ? 0 : running);
  }

  int? get remainingSeconds {
    final duration = roundDurationSeconds;
    if (duration == null) return null;
    final remaining = duration - elapsedSeconds;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isBo3SeriesComplete =>
      profile == TimerProfile.bo3 &&
      (playerGamesWon >= TimerConfig.gamesToWinBo3 ||
          opponentGamesWon >= TimerConfig.gamesToWinBo3);

  bool get isRoundExpired =>
      isCountdown && remainingSeconds != null && remainingSeconds! <= 0;

  int get displaySeconds {
    if (isCountdown) {
      return (remainingSeconds ?? 0).clamp(0, 86400);
    }
    return elapsedSeconds.clamp(0, 86400);
  }

  MatchTimerState copyWith({
    TimerProfile? profile,
    int? bankedSeconds,
    DateTime? runningSince,
    bool clearRunningSince = false,
    DateTime? observedAt,
    int? playerGamesWon,
    int? opponentGamesWon,
    int? currentBo3Game,
  }) {
    return MatchTimerState(
      profile: profile ?? this.profile,
      bankedSeconds: bankedSeconds ?? this.bankedSeconds,
      runningSince:
          clearRunningSince ? null : (runningSince ?? this.runningSince),
      observedAt: observedAt ?? this.observedAt,
      playerGamesWon: playerGamesWon ?? this.playerGamesWon,
      opponentGamesWon: opponentGamesWon ?? this.opponentGamesWon,
      currentBo3Game: currentBo3Game ?? this.currentBo3Game,
    );
  }

  /// Restaura de uma sessão persistida.
  ///
  /// Sessões antigas (antes do relógio de parede) não têm [runningSince]:
  /// nesse caso o timer retoma a partir de [now], sem contar o tempo fechado.
  factory MatchTimerState.fromSessionFields({
    required TimerProfile profile,
    required bool isRunning,
    required int elapsedSeconds,
    DateTime? runningSince,
    required int playerGamesWon,
    required int opponentGamesWon,
    required int currentBo3Game,
    required DateTime now,
  }) {
    return MatchTimerState(
      profile: profile,
      bankedSeconds: elapsedSeconds,
      runningSince: isRunning ? (runningSince ?? now) : null,
      observedAt: now,
      playerGamesWon: playerGamesWon,
      opponentGamesWon: opponentGamesWon,
      currentBo3Game: currentBo3Game,
    );
  }
}
