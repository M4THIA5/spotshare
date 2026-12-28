import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/l10n/l10n.dart';
import 'package:spotshare/core/routing/app_router.dart';
import 'package:spotshare/core/routing/app_routes.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/features/auth/auth_providers.dart';
import 'package:spotshare/features/auth/domain/auth_repository.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

const _phone = Size(400, 800);
const _tablet = Size(900, 1200);

/// Monte l'app avec le vrai routeur, ouvert sur [location].
Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  String location = AppRoutes.feed,
  Size size = _phone,
  Locale locale = const Locale('fr'),
  ThemeMode themeMode = ThemeMode.light,
  List<Override> overrides = const [],
}) async {
  _resize(tester, size);
  addTearDown(tester.view.reset);

  final container = ProviderContainer.test(overrides: overrides);
  final router = container.read(routerProvider)..go(location);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: themeMode,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return router;
}

void _resize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

/// Une page vide affiche son chemin dans son `AppBar`.
Finder _page(String path) => find.widgetWithText(AppBar, path);

void main() {
  group('routes', () {
    for (final path in [AppRoutes.feed, AppRoutes.map, AppRoutes.dashboard]) {
      testWidgets('$path est un onglet', (tester) async {
        await _pumpRouter(tester, location: path);

        expect(_page(path), findsOneWidget);
        expect(find.byType(NavigationBar), findsOneWidget);
      });
    }

    for (final path in [
      AppRoutes.newSpot,
      AppRoutes.spotDetail('abc'),
      AppRoutes.editSpot('abc'),
      AppRoutes.editProfile,
      AppRoutes.settings,
    ]) {
      testWidgets('$path est plein écran, sans onglets', (tester) async {
        await _pumpRouter(tester, location: path);

        expect(_page(path), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      });
    }

    testWidgets('/spots/new n’est pas pris pour un id de spot', (tester) async {
      final router = await _pumpRouter(tester, location: AppRoutes.newSpot);

      expect(router.state.pathParameters, isEmpty);
    });

    testWidgets('la fiche lieu reçoit l’id de l’URL', (tester) async {
      final router = await _pumpRouter(
        tester,
        location: AppRoutes.spotDetail('abc'),
      );

      expect(router.state.pathParameters['id'], 'abc');
    });

    testWidgets('chemin inconnu : page introuvable, retour à l’accueil', (
      tester,
    ) async {
      await _pumpRouter(tester, location: '/inconnu');
      expect(find.text('Page introuvable'), findsOneWidget);

      await tester.tap(find.text("Retour à l'accueil"));
      await tester.pumpAndSettle();

      expect(_page(AppRoutes.feed), findsOneWidget);
    });
  });

  group('authentification', () {
    testWidgets('on passe de la connexion à l’inscription et retour', (
      tester,
    ) async {
      await _pumpRouter(tester, location: AppRoutes.login);
      expect(_page('Connexion'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.text('Pas encore de compte ? Créez-en un'));
      await tester.pumpAndSettle();
      expect(_page('Créer un compte'), findsOneWidget);

      await tester.tap(find.text('Déjà un compte ? Connectez-vous'));
      await tester.pumpAndSettle();
      expect(_page('Connexion'), findsOneWidget);
    });

    testWidgets('connexion réussie : arrivée sur le feed', (tester) async {
      final repository = _MockAuthRepository();
      when(() => repository.signIn(email: 'a@b.fr', password: 'secret'))
          .thenAnswer((_) async {});
      await _pumpRouter(
        tester,
        location: AppRoutes.login,
        overrides: [authRepositoryProvider.overrideWithValue(repository)],
      );

      await tester.enterText(find.byType(TextFormField).first, 'a@b.fr');
      await tester.enterText(find.byType(TextFormField).last, 'secret');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(_page(AppRoutes.feed), findsOneWidget);
    });
  });

  group('onglets', () {
    testWidgets('toucher un onglet change de page', (tester) async {
      await _pumpRouter(tester);

      await tester.tap(find.text('Carte'));
      await tester.pumpAndSettle();

      expect(_page(AppRoutes.map), findsOneWidget);
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 1);
    });

    testWidgets('NavigationRail sur tablette', (tester) async {
      await _pumpRouter(tester, size: _tablet);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.tap(find.text('Mes spots'));
      await tester.pumpAndSettle();

      expect(_page(AppRoutes.dashboard), findsOneWidget);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.selectedIndex, 2);
    });

    testWidgets('redimensionner conserve l’onglet courant', (tester) async {
      await _pumpRouter(tester, location: AppRoutes.map);

      _resize(tester, _tablet);
      await tester.pumpAndSettle();

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(_page(AppRoutes.map), findsOneWidget);
    });

    testWidgets('libellés anglais, thème sombre', (tester) async {
      await _pumpRouter(
        tester,
        locale: const Locale('en'),
        themeMode: ThemeMode.dark,
      );

      expect(find.text('Feed'), findsOneWidget);
      expect(find.text('Map'), findsOneWidget);
      expect(find.text('My spots'), findsOneWidget);
    });
  });
}
