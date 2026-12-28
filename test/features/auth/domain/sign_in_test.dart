import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/domain/auth_repository.dart';
import 'package:spotshare/features/auth/domain/sign_in.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late _MockAuthRepository repository;
  late SignIn signIn;

  setUp(() {
    repository = _MockAuthRepository();
    signIn = SignIn(repository);
    when(
      () => repository.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
  });

  test('retire les espaces autour de l’email, pas du mot de passe', () async {
    await signIn(email: ' camille@example.com ', password: ' secret ');

    verify(
      () =>
          repository.signIn(email: 'camille@example.com', password: ' secret '),
    ).called(1);
  });

  // Un compte ancien peut avoir un mot de passe de moins de 8 caractères :
  // la longueur n'est contrôlée qu'à l'inscription.
  test('accepte un mot de passe court', () async {
    await signIn(email: 'camille@example.com', password: 'court');

    verify(
      () => repository.signIn(email: 'camille@example.com', password: 'court'),
    ).called(1);
  });

  test('email invalide : ValidationFailure, sans appel réseau', () async {
    await expectLater(
      signIn(email: 'camille', password: 'secret'),
      throwsA(const ValidationFailure('email')),
    );
    verifyZeroInteractions(repository);
  });

  test('mot de passe vide : ValidationFailure, sans appel réseau', () async {
    await expectLater(
      signIn(email: 'camille@example.com', password: ''),
      throwsA(const ValidationFailure('password')),
    );
    verifyZeroInteractions(repository);
  });
}
