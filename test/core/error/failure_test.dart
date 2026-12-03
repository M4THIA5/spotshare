import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/error/failure.dart';

void main() {
  group('Failure', () {
    test('échecs sans champ : égaux si même type', () {
      expect(const NetworkFailure(), const NetworkFailure());
      expect(const NetworkFailure(), isNot(const UnknownFailure()));
      expect(
        const NotFoundFailure().hashCode,
        const NotFoundFailure().hashCode,
      );
    });

    test('AuthFailure : égalité par code', () {
      expect(
        const AuthFailure('weak-password'),
        const AuthFailure('weak-password'),
      );
      expect(
        const AuthFailure('weak-password'),
        isNot(const AuthFailure('invalid-credential')),
      );
    });

    test('ValidationFailure : égalité par champ', () {
      expect(
        const ValidationFailure('title'),
        const ValidationFailure('title'),
      );
      expect(
        const ValidationFailure('title'),
        isNot(const ValidationFailure('address')),
      );
    });
  });
}
