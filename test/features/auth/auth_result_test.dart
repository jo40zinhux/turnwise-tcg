import 'package:flutter_test/flutter_test.dart';
import 'package:turnwise_tcg/features/auth/domain/auth_result.dart';
import 'package:turnwise_tcg/features/auth/presentation/auth_failure_l10n.dart';

import '../../support/l10n_test_helpers.dart';

void main() {
  group('AuthResult', () {
    test('success state', () {
      const result = AuthResult.success(userId: 'uid-1');
      expect(result.isSuccess, isTrue);
      expect(result.isCancelled, isFalse);
      expect(result.failure, isNull);
      expect(result.userId, 'uid-1');
    });

    test('cancelled state', () {
      const result = AuthResult.cancelled();
      expect(result.isSuccess, isFalse);
      expect(result.isCancelled, isTrue);
    });

    test('failure carries reason and provider code', () {
      const result = AuthResult.failure(
        AuthFailure.network,
        errorCode: 'network-request-failed',
      );
      expect(result.isSuccess, isFalse);
      expect(result.failure, AuthFailure.network);
      expect(result.errorCode, 'network-request-failed');
    });
  });

  group('AuthFailureL10n', () {
    test('every failure has a pt-BR message', () {
      for (final failure in AuthFailure.values) {
        expect(failure.message(testL10n), isNotEmpty, reason: '$failure');
      }
    });

    test('unknown failure shows the provider code when available', () {
      expect(
        AuthFailure.unknown.message(testL10n, errorCode: 'weird-code'),
        'Não foi possível entrar (weird-code). Tente novamente.',
      );
      expect(
        AuthFailure.unknown.message(testL10n),
        'Não foi possível entrar. Tente novamente.',
      );
    });
  });
}
