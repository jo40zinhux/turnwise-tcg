import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:turnwise_tcg/core/utils/clock.dart';
import 'package:turnwise_tcg/features/auth/providers/auth_providers.dart';
import 'package:turnwise_tcg/features/match/domain/match_session.dart';
import 'package:turnwise_tcg/features/match/presentation/providers/match_session_providers.dart';
import 'package:turnwise_tcg/features/match/presentation/services/match_session_persist_coordinator.dart';
import 'package:turnwise_tcg/features/timer/domain/timer_config.dart';
import 'package:turnwise_tcg/features/timer/domain/timer_profile.dart';
import 'package:turnwise_tcg/features/timer/presentation/providers/match_timer_providers.dart';

const _gameId = 'pokemon';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final t0 = DateTime(2026, 12, 11, 20);
  late DateTime now;
  late ProviderContainer container;

  Future<ProviderContainer> buildContainer() async {
    final prefs = await SharedPreferences.getInstance();
    return ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
      ],
    );
  }

  MatchSession? storedSession() =>
      container.read(matchSessionRepositoryProvider).getActiveSession();

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    now = t0;
    container = await buildContainer();
  });

  tearDown(() => container.dispose());

  test('persists runningSince when the profile is chosen', () async {
    container.read(matchTimerProvider(_gameId).notifier).setProfile(
          TimerProfile.round,
        );
    await container
        .read(matchSessionPersistCoordinatorProvider(_gameId))
        .flushNow();

    final session = storedSession()!;
    expect(session.timerIsRunning, isTrue);
    expect(session.timerRunningSince, t0);
    expect(session.timerElapsedSeconds, 0);
  });

  test('reopening the match counts the time the app was closed', () async {
    container.read(matchTimerProvider(_gameId).notifier).setProfile(
          TimerProfile.round,
        );
    await container
        .read(matchSessionPersistCoordinatorProvider(_gameId))
        .flushNow();
    container.dispose();

    now = t0.add(const Duration(minutes: 12));
    container = await buildContainer();

    final state = container.read(matchTimerProvider(_gameId))!;
    expect(state.isRunning, isTrue);
    expect(state.elapsedSeconds, 12 * 60);
    expect(state.remainingSeconds, TimerConfig.roundDurationSeconds - 12 * 60);
  });

  test('round that ended while closed is restored as expired', () async {
    container.read(matchTimerProvider(_gameId).notifier).setProfile(
          TimerProfile.bo1,
        );
    await container
        .read(matchSessionPersistCoordinatorProvider(_gameId))
        .flushNow();
    container.dispose();

    now = t0.add(const Duration(hours: 3));
    container = await buildContainer();

    final state = container.read(matchTimerProvider(_gameId))!;
    expect(state.isRoundExpired, isTrue);
    expect(state.isRunning, isFalse);
    expect(state.remainingSeconds, 0);

    await container
        .read(matchSessionPersistCoordinatorProvider(_gameId))
        .flushNow();
    final session = storedSession()!;
    expect(session.timerIsRunning, isFalse);
    expect(session.timerRunningSince, isNull);
    expect(session.timerElapsedSeconds, TimerConfig.roundDurationSeconds);
  });

  test('pause persists the banked time and clears runningSince', () async {
    final notifier = container.read(matchTimerProvider(_gameId).notifier);
    notifier.setProfile(TimerProfile.casual);

    now = t0.add(const Duration(seconds: 75));
    notifier.togglePause();
    await container
        .read(matchSessionPersistCoordinatorProvider(_gameId))
        .flushNow();

    final session = storedSession()!;
    expect(session.timerIsRunning, isFalse);
    expect(session.timerRunningSince, isNull);
    expect(session.timerElapsedSeconds, 75);
  });

  test('a paused match does not count the time it was closed', () async {
    final notifier = container.read(matchTimerProvider(_gameId).notifier);
    notifier.setProfile(TimerProfile.casual);
    now = t0.add(const Duration(seconds: 75));
    notifier.togglePause();
    await container
        .read(matchSessionPersistCoordinatorProvider(_gameId))
        .flushNow();
    container.dispose();

    now = t0.add(const Duration(hours: 1));
    container = await buildContainer();

    final state = container.read(matchTimerProvider(_gameId))!;
    expect(state.isPaused, isTrue);
    expect(state.elapsedSeconds, 75);
  });
}
