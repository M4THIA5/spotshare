import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/auth_providers.dart';
import 'package:spotshare/features/auth/domain/auth_repository.dart';
import 'package:spotshare/features/auth/presentation/auth_notifier.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _email = 'camille@example.com';
const _password = '12345678';

void main() {
  late _MockAuthRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = _MockAuthRepository();
    container = ProviderContainer.test(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
  });

  test('signIn : chargement puis succès', () async {
    final response = Completer<void>();
    when(() => repository.signIn(email: _email, password: _password))
        .thenAnswer((_) => response.future);
    final provider = authNotifierProvider(AuthMode.signIn);
    container.listen(provider, (_, _) {});

    final submission = container
        .read(provider.notifier)
        .submit(email: _email, password: _password);
    expect(container.read(provider).isLoading, isTrue);

    response.complete();
    await submission;
    expect(container.read(provider), isA<AsyncData<void>>());
  });

  test('signUp : l’échec est exposé, sans toucher à la connexion', () async {
    when(() => repository.signUp(email: _email, password: _password))
        .thenThrow(const AuthFailure('email-already-in-use'));
    final provider = authNotifierProvider(AuthMode.signUp);
    final signInProvider = authNotifierProvider(AuthMode.signIn);
    container
      ..listen(provider, (_, _) {})
      ..listen(signInProvider, (_, _) {});

    await container
        .read(provider.notifier)
        .submit(email: _email, password: _password);

    expect(
      container.read(provider).error,
      const AuthFailure('email-already-in-use'),
    );
    expect(container.read(signInProvider).hasError, isFalse);
  });

  test('page fermée pendant l’appel : aucune erreur', () async {
    final response = Completer<void>();
    when(() => repository.signIn(email: _email, password: _password))
        .thenAnswer((_) => response.future);
    final provider = authNotifierProvider(AuthMode.signIn);
    final page = container.listen(provider, (_, _) {});
    final submission = container
        .read(provider.notifier)
        .submit(email: _email, password: _password);

    page.close();
    await container.pump();
    response.complete();

    await expectLater(submission, completes);
  });
}
