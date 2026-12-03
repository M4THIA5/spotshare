import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/widgets/error_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('affiche le message traduit de la Failure', (tester) async {
    await tester.pumpApp(const ErrorView(failure: NetworkFailure()));

    expect(find.text('Hors connexion'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
  });

  testWidgets('traduit en anglais', (tester) async {
    await tester.pumpApp(
      const ErrorView(failure: UnknownFailure()),
      locale: const Locale('en'),
    );

    expect(find.text('Something went wrong'), findsOneWidget);
  });

  testWidgets('sans onRetry : pas de bouton', (tester) async {
    await tester.pumpApp(const ErrorView(failure: UnknownFailure()));

    expect(find.text('Réessayer'), findsNothing);
  });

  testWidgets('avec onRetry : le bouton appelle le callback', (tester) async {
    var retried = 0;
    await tester.pumpApp(
      ErrorView(failure: const UnknownFailure(), onRetry: () => retried++),
    );

    await tester.tap(find.text('Réessayer'));

    expect(retried, 1);
  });

  testWidgets('s’affiche en thème sombre', (tester) async {
    await tester.pumpApp(
      const ErrorView(failure: NotFoundFailure()),
      themeMode: ThemeMode.dark,
    );

    expect(find.text("Ce spot n'existe plus"), findsOneWidget);
  });
}
