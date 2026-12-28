import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/auth_repository.dart';
import 'package:spotshare/features/auth/domain/sign_up.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late SignUp signUp;

  setUp(() {
    repository = _MockAuthRepository();
    signUp = SignUp(repository);
    when(
      () => repository.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
  });

  test('crée le compte avec l’email nettoyé', () async {
    await signUp(email: ' camille@example.com ', password: '12345678');

    verify(
      () =>
          repository.signUp(email: 'camille@example.com', password: '12345678'),
    ).called(1);
  });

  test('email invalide : ValidationFailure, sans appel réseau', () async {
    await expectLater(
      signUp(email: 'camille', password: '12345678'),
      throwsA(const ValidationFailure('email')),
    );
    verifyZeroInteractions(repository);
  });

  test('mot de passe trop court : ValidationFailure', () async {
    await expectLater(
      signUp(email: 'camille@example.com', password: '1234567'),
      throwsA(const ValidationFailure('password')),
    );
    verifyZeroInteractions(repository);
  });
}
