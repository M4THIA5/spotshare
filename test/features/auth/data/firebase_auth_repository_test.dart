import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/data/firebase_auth_repository.dart';
import 'package:spotshare/features/auth/domain/auth_user.dart';

class _MockFirebaseAuth extends Mock implements FirebaseAuth {}

class _MockUser extends Mock implements User {}

class _MockUserCredential extends Mock implements UserCredential {}

const _email = 'camille@example.com';
const _password = '12345678';

void main() {
  late _MockFirebaseAuth auth;
  late FirebaseAuthRepository repository;

  setUp(() {
    auth = _MockFirebaseAuth();
    repository = FirebaseAuthRepository(auth);
  });

  test('watchUser émet null puis l’utilisateur connecté', () {
    final user = _MockUser();
    when(() => user.uid).thenReturn('u1');
    when(() => user.email).thenReturn(_email);
    when(() => user.displayName).thenReturn('Camille');
    when(auth.authStateChanges)
        .thenAnswer((_) => Stream.fromIterable([null, user]));

    expect(
      repository.watchUser(),
      emitsInOrder([
        null,
        const AuthUser(id: 'u1', email: _email, displayName: 'Camille'),
      ]),
    );
  });

  test('signIn connecte avec email et mot de passe', () async {
    when(
      () => auth.signInWithEmailAndPassword(email: _email, password: _password),
    ).thenAnswer((_) async => _MockUserCredential());

    await repository.signIn(email: _email, password: _password);

    verify(
      () => auth.signInWithEmailAndPassword(email: _email, password: _password),
    ).called(1);
  });

  test('signIn convertit une erreur Firebase en AuthFailure', () {
    when(
      () => auth.signInWithEmailAndPassword(email: _email, password: _password),
    ).thenThrow(FirebaseAuthException(code: 'invalid-credential'));

    expect(
      repository.signIn(email: _email, password: _password),
      throwsA(const AuthFailure('invalid-credential')),
    );
  });

  test('signUp crée le compte', () async {
    when(
      () => auth.createUserWithEmailAndPassword(
        email: _email,
        password: _password,
      ),
    ).thenAnswer((_) async => _MockUserCredential());

    await repository.signUp(email: _email, password: _password);

    verify(
      () => auth.createUserWithEmailAndPassword(
        email: _email,
        password: _password,
      ),
    ).called(1);
  });

  test('signUp convertit une erreur Firebase en AuthFailure', () {
    when(
      () => auth.createUserWithEmailAndPassword(
        email: _email,
        password: _password,
      ),
    ).thenThrow(FirebaseAuthException(code: 'email-already-in-use'));

    expect(
      repository.signUp(email: _email, password: _password),
      throwsA(const AuthFailure('email-already-in-use')),
    );
  });

  test('toute autre exception devient UnknownFailure', () {
    when(
      () => auth.signInWithEmailAndPassword(email: _email, password: _password),
    ).thenThrow(const FormatException());

    expect(
      repository.signIn(email: _email, password: _password),
      throwsA(const UnknownFailure()),
    );
  });
}
