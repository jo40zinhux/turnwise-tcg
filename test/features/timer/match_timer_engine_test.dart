import 'package:flutter_test/flutter_test.dart';
import 'package:turnwise_tcg/features/timer/domain/match_timer_engine.dart';
import 'package:turnwise_tcg/features/timer/domain/match_timer_state.dart';
import 'package:turnwise_tcg/features/timer/domain/timer_config.dart';
import 'package:turnwise_tcg/features/timer/domain/timer_profile.dart';

void main() {
  const engine = MatchTimerEngine();
  final t0 = DateTime(2026, 12, 11, 20);
  DateTime at(int seconds) => t0.add(Duration(seconds: seconds));

  group('count-up (casual)', () {
    test('elapsed time comes from the clock, not from ticks', () {
      final state = MatchTimerState.initial(TimerProfile.casual, t0);

      final later = engine.observe(state, at(95));

      expect(later.elapsedSeconds, 95);
      expect(later.displaySeconds, 95);
      expect(later.remainingSeconds, isNull);
      expect(later.isRunning, isTrue);
    });
  });

  group('countdown (round)', () {
    test('remaining time decreases with the clock', () {
      final state = MatchTimerState.initial(TimerProfile.round, t0);

      final later = engine.observe(state, at(10));

      expect(
        later.remainingSeconds,
        TimerConfig.roundDurationSeconds - 10,
      );
    });

    test('a long background gap counts in full', () {
      final state = MatchTimerState.initial(TimerProfile.round, t0);

      final later = engine.observe(state, at(20 * 60));

      expect(later.elapsedSeconds, 20 * 60);
      expect(later.remainingSeconds, 30 * 60);
    });

    test('stops at zero when the round ends while away', () {
      final state = MatchTimerState.initial(TimerProfile.round, t0);

      final later = engine.observe(state, at(2 * 60 * 60));

      expect(later.isRunning, isFalse);
      expect(later.remainingSeconds, 0);
      expect(later.isRoundExpired, isTrue);
      expect(later.elapsedSeconds, TimerConfig.roundDurationSeconds);
    });

    test('expired round cannot be resumed with pause', () {
      final expired = engine.observe(
        MatchTimerState.initial(TimerProfile.round, t0),
        at(TimerConfig.roundDurationSeconds),
      );

      final toggled = engine.togglePause(expired, at(4000));

      expect(toggled.isRunning, isFalse);
      expect(toggled.remainingSeconds, 0);
    });
  });

  group('pause', () {
    test('paused time does not count', () {
      var state = MatchTimerState.initial(TimerProfile.casual, t0);

      state = engine.togglePause(state, at(30));
      expect(state.isPaused, isTrue);
      expect(state.elapsedSeconds, 30);

      state = engine.observe(state, at(600));
      expect(state.elapsedSeconds, 30);

      state = engine.togglePause(state, at(600));
      state = engine.observe(state, at(610));
      expect(state.isRunning, isTrue);
      expect(state.elapsedSeconds, 40);
    });
  });

  test('resetRound restarts the count from now', () {
    final state = engine.observe(
      MatchTimerState.initial(TimerProfile.round, t0),
      at(500),
    );

    final reset = engine.resetRound(state, at(500));
    final later = engine.observe(reset, at(510));

    expect(later.elapsedSeconds, 10);
    expect(later.remainingSeconds, TimerConfig.roundDurationSeconds - 10);
  });

  group('bo3', () {
    test('game win starts the next game with a fresh round', () {
      var state = MatchTimerState.initial(TimerProfile.bo3, t0);
      state = engine.recordPlayerGameWin(state, at(900));

      expect(state.playerGamesWon, 1);
      expect(state.currentBo3Game, 2);
      expect(state.remainingSeconds, TimerConfig.roundDurationSeconds);

      state = engine.observe(state, at(960));
      expect(state.remainingSeconds, TimerConfig.roundDurationSeconds - 60);
    });

    test('series stops the timer after two wins', () {
      var state = MatchTimerState.initial(TimerProfile.bo3, t0);
      state = engine.recordPlayerGameWin(state, at(100));
      state = engine.recordPlayerGameWin(state, at(200));

      expect(state.isBo3SeriesComplete, isTrue);
      expect(state.isRunning, isFalse);
      expect(state.elapsedSeconds, 100);
    });

    test('pause is ignored once the series is complete', () {
      var state = MatchTimerState.initial(TimerProfile.bo3, t0);
      state = engine.recordOpponentGameWin(state, at(100));
      state = engine.recordOpponentGameWin(state, at(200));

      final toggled = engine.togglePause(state, at(300));
      expect(toggled.isRunning, isFalse);
    });
  });

  group('restore from session', () {
    test('running session keeps counting from runningSince', () {
      final restored = MatchTimerState.fromSessionFields(
        profile: TimerProfile.round,
        isRunning: true,
        elapsedSeconds: 120,
        runningSince: at(0),
        playerGamesWon: 0,
        opponentGamesWon: 0,
        currentBo3Game: 1,
        now: at(300),
      );

      expect(restored.elapsedSeconds, 420);
    });

    test('legacy session without runningSince resumes from now', () {
      final restored = MatchTimerState.fromSessionFields(
        profile: TimerProfile.round,
        isRunning: true,
        elapsedSeconds: 120,
        playerGamesWon: 0,
        opponentGamesWon: 0,
        currentBo3Game: 1,
        now: at(300),
      );

      expect(restored.elapsedSeconds, 120);
      expect(restored.isRunning, isTrue);
    });

    test('paused session ignores the gap', () {
      final restored = MatchTimerState.fromSessionFields(
        profile: TimerProfile.casual,
        isRunning: false,
        elapsedSeconds: 120,
        runningSince: at(0),
        playerGamesWon: 0,
        opponentGamesWon: 0,
        currentBo3Game: 1,
        now: at(9000),
      );

      expect(restored.elapsedSeconds, 120);
      expect(restored.isPaused, isTrue);
    });

    test('a clock moved backwards never produces negative time', () {
      final state = MatchTimerState.initial(TimerProfile.casual, at(100));

      expect(engine.observe(state, at(40)).elapsedSeconds, 0);
    });
  });
}
