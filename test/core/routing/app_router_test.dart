import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'package:spotshare/features/auth/domain/auth_user.dart';
import 'package:spotshare/shared/user/domain/user_preferences.dart';
import 'package:spotshare/shared/user/domain/user_profile.dart';
import 'package:spotshare/shared/user/domain/user_repository.dart';
import 'package:spotshare/shared/user/user_providers.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUserRepository extends Mock implements UserRepository {}

/// Repository de profils où toute création réussit.
_MockUserRepository _userRepository() {
  final users = _MockUserRepository();
  when(() => users.createProfileIfAbsent(any())).thenAnswer((_) async {});
  return users;
}

const _camille = AuthUser(id: 'u1', email: 'camille@example.com');

const _phone = Size(400, 800);
const _tablet = Size(900, 1200);

/// Monte l'app avec le vrai routeur, ouvert sur [location]. Sans [session],
/// l'utilisateur est connecté.
Future<GoRouter> _pumpRouter(
  WidgetTester tester, {
  String location = AppRoutes.feed,
  Size size = _phone,
  Locale locale = const Locale('fr'),
  ThemeMode themeMode = ThemeMode.light,
  Stream<AuthUser?>? session,
  UserRepository? users,
}) async {
  _resize(tester, size);
  addTearDown(tester.view.reset);

  final repository = _MockAuthRepository();
  when(repository.watchUser)
      .thenAnswer((_) => session ?? Stream.value(_camille));
  final container = ProviderContainer.test(
    overrides: [
      authRepositoryProvider.overrideWithValue(repository),
      userRepositoryProvider.overrideWithValue(users ?? _userRepository()),
    ],
  );
  // `listen`, comme le `ref.watch` de l'app : Riverpod met en pause un
  // provider que personne n'écoute, et la session ne serait jamais lue.
  final router = container.listen(routerProvider, (_, _) {}).read()
    ..go(location);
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
  setUpAll(
    () => registerFallbackValue(
      const UserProfile(
        id: '',
        displayName: '',
        avatarUrl: null,
        bio: '',
        preferences: UserPreferences(),
      ),
    ),
  );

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
    // Session pilotée par le test : `add(user)` = connexion, `add(null)` =
    // déconnexion.
    late StreamController<AuthUser?> session;

    setUp(() => session = StreamController<AuthUser?>());
    // Sans `return` : le `Future` de `close()` ne se termine jamais si le flux
    // n'a pas été écouté, et le test resterait bloqué.
    tearDown(() {
      session.close();
    });

    testWidgets('session pas encore connue : aucune page affichée', (
      tester,
    ) async {
      await _pumpRouter(tester, session: session.stream);

      expect(find.byType(Scaffold), findsNothing);
    });

    testWidgets('non connecté : connexion, puis retour à la page demandée', (
      tester,
    ) async {
      session.add(null);
      await _pumpRouter(
        tester,
        location: AppRoutes.spotDetail('abc'),
        session: session.stream,
      );
      expect(_page('Connexion'), findsOneWidget);

      session.add(_camille);
      await tester.pumpAndSettle();

      expect(_page(AppRoutes.spotDetail('abc')), findsOneWidget);
    });

    testWidgets('la page demandée survit au passage par l’inscription', (
      tester,
    ) async {
      session.add(null);
      await _pumpRouter(
        tester,
        location: AppRoutes.spotDetail('abc'),
        session: session.stream,
      );

      await tester.tap(find.text('Pas encore de compte ? Créez-en un'));
      await tester.pumpAndSettle();
      expect(_page('Créer un compte'), findsOneWidget);
      await tester.tap(find.text('Déjà un compte ? Connectez-vous'));
      await tester.pumpAndSettle();
      expect(_page('Connexion'), findsOneWidget);
      session.add(_camille);
      await tester.pumpAndSettle();

      expect(_page(AppRoutes.spotDetail('abc')), findsOneWidget);
    });

    for (final path in [AppRoutes.login, AppRoutes.register]) {
      testWidgets('déjà connecté : $path mène au feed', (tester) async {
        await _pumpRouter(tester, location: path);

        expect(_page(AppRoutes.feed), findsOneWidget);
      });
    }

    testWidgets('connexion : le profil manquant est créé', (tester) async {
      final users = _userRepository();
      session.add(null);
      await _pumpRouter(tester, session: session.stream, users: users);
      verifyNever(() => users.createProfileIfAbsent(any()));

      session.add(_camille);
      await tester.pumpAndSettle();

      verify(() => users.createProfileIfAbsent(any())).called(1);
    });

    testWidgets('déconnexion : retour à la connexion', (tester) async {
      session.add(_camille);
      await _pumpRouter(
        tester,
        location: AppRoutes.dashboard,
        session: session.stream,
      );
      expect(_page(AppRoutes.dashboard), findsOneWidget);

      session.add(null);
      await tester.pumpAndSettle();

      expect(_page('Connexion'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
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
