import 'package:flutter_test/flutter_test.dart';
import 'package:turnwise_tcg/core/platform/screen_wakelock.dart';
import 'package:turnwise_tcg/features/match/presentation/services/match_wakelock_controller.dart';

class _FakeScreenWakelock implements ScreenWakelock {
  final calls = <String>[];

  @override
  Future<void> enable() async => calls.add('enable');

  @override
  Future<void> disable() async => calls.add('disable');
}

void main() {
  late _FakeScreenWakelock wakelock;
  late MatchWakelockController controller;

  setUp(() {
    wakelock = _FakeScreenWakelock();
    controller = MatchWakelockController(wakelock);
  });

  group('MatchWakelockController', () {
    test('enables when entering the match with the preference on', () async {
      await controller.sync(keepAwake: true);

      expect(wakelock.calls, ['enable']);
      expect(controller.isHeld, isTrue);
    });

    test('does nothing when the preference is off', () async {
      await controller.sync(keepAwake: false);
      await controller.release();

      expect(wakelock.calls, isEmpty);
      expect(controller.isHeld, isFalse);
    });

    test('follows the preference while the match is open', () async {
      await controller.sync(keepAwake: true);
      await controller.sync(keepAwake: false);
      await controller.sync(keepAwake: true);

      expect(wakelock.calls, ['enable', 'disable', 'enable']);
    });

    test('does not call the platform again for the same state', () async {
      await controller.sync(keepAwake: true);
      await controller.sync(keepAwake: true);

      expect(wakelock.calls, ['enable']);
    });

    test('releases the screen when leaving the match', () async {
      await controller.sync(keepAwake: true);
      await controller.release();

      expect(wakelock.calls, ['enable', 'disable']);
      expect(controller.isHeld, isFalse);
    });
  });
}
