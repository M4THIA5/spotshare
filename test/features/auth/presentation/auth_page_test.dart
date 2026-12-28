import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/auth/auth_providers.dart';
import 'package:spotshare/features/auth/domain/auth_repository.dart';
import 'package:spotshare/features/auth/presentation/auth_notifier.dart';
import 'package:spotshare/features/auth/presentation/auth_page.dart';

import '../../../helpers/pump_app.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _email = 'camille@example.com';

void main() {
  late _MockAuthRepository repository;

  setUp(() => repository = _MockAuthRepository());

  Future<void> pumpPage(
    WidgetTester tester,
    AuthMode mode, {
    Locale locale = const Locale('fr'),
    ThemeMode themeMode = ThemeMode.light,
  }) => tester.pumpApp(
    AuthPage(mode: mode),
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
    locale: locale,
    themeMode: themeMode,
  );

  Future<void> fill(WidgetTester tester, String email, String password) async {
    await tester.enterText(find.byType(TextFormField).first, email);
    await tester.enterText(find.byType(TextFormField).last, password);
  }

  testWidgets('champs invalides : messages sous les champs, aucun envoi', (
    tester,
  ) async {
    await pumpPage(tester, AuthMode.signUp);

    await fill(tester, 'camille', '1234567');
    await tester.tap(find.text("S'inscrire"));
    await tester.pump();

    expect(find.text('Adresse e-mail invalide'), findsOneWidget);
    expect(find.text('8 caractères minimum'), findsOneWidget);
    verifyZeroInteractions(repository);
  });

  testWidgets('pendant l’envoi, le bouton est désactivé', (tester) async {
    when(() => repository.signIn(email: _email, password: 'secret'))
        .thenAnswer((_) => Completer<void>().future);
    await pumpPage(tester, AuthMode.signIn);

    await fill(tester, _email, 'secret');
    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('identifiants refusés : message traduit', (tester) async {
    when(() => repository.signIn(email: _email, password: 'secret'))
        .thenThrow(const AuthFailure('invalid-credential'));
    await pumpPage(tester, AuthMode.signIn);

    await fill(tester, _email, 'secret');
    await tester.tap(find.text('Se connecter'));
    await tester.pumpAndSettle();

    expect(find.text('E-mail ou mot de passe incorrect'), findsOneWidget);
  });

  testWidgets('le mot de passe est masqué, puis affichable', (tester) async {
    await pumpPage(tester, AuthMode.signIn);
    bool isObscured() =>
        tester.widget<TextField>(find.byType(TextField).last).obscureText;
    expect(isObscured(), isTrue);

    await tester.tap(find.byTooltip('Afficher le mot de passe'));
    await tester.pump();

    expect(isObscured(), isFalse);
  });

  testWidgets('anglais, thème sombre', (tester) async {
    await pumpPage(
      tester,
      AuthMode.signUp,
      locale: const Locale('en'),
      themeMode: ThemeMode.dark,
    );

    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Sign up'), findsOneWidget);
  });
}
