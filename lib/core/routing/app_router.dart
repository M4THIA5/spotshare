import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/presentation/auth_notifier.dart';
import '../../features/auth/presentation/auth_page.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'auth_redirect.dart';
import 'not_found_page.dart';
import 'placeholder_page.dart';

/// Routeur de l'app, à passer à `MaterialApp.router(routerConfig: ...)`.
///
/// À lire avec `ref.watch` : Riverpod met en pause un provider que personne
/// n'écoute, et la redirection attendrait la session indéfiniment.
///
/// Chaque feature remplace le [PlaceholderPage] de sa route par sa vraie page.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.feed,
    // Asynchrone : au lancement, aucune page ne s'affiche tant que Firebase
    // n'a pas dit si une session existe. Ensuite, lire la valeur courante et
    // non `.future`, encore périmé quand `ref.listen` (plus bas) est prévenu.
    redirect: (context, state) async {
      final session = ref.read(authStateProvider);
      final user = session.hasValue
          ? session.value
          : await ref.read(authStateProvider.future);
      return authRedirect(isSignedIn: user != null, location: state.uri);
    },
    errorBuilder: (context, state) => const NotFoundPage(),
    routes: [
      _tabs,
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const AuthPage(mode: AuthMode.signIn),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => const AuthPage(mode: AuthMode.signUp),
      ),
      // Avant `/spots/:id`, sinon « new » serait lu comme un id.
      _page(AppRoutes.newSpot),
      _page(
        AppRoutes.spotDetail(':id'),
        // Route enfant : « retour » depuis l'édition ramène à la fiche.
        routes: [_page('edit')],
      ),
      _page(AppRoutes.editProfile),
      _page(AppRoutes.settings),
    ],
  );
  // Connexion ou déconnexion : la redirection est réévaluée sur place.
  ref.listen(authStateProvider, (_, _) => router.refresh());
  // Le routeur vit aussi longtemps que l'app : il garde actif ce provider,
  // qu'aucune page n'affiche.
  ref.listen(profileSetupProvider, (_, _) {});
  ref.onDispose(router.dispose);
  return router;
});

/// Les trois onglets. `indexedStack` garde chaque onglet en vie : son état et
/// sa position de scroll sont conservés quand on en change.
final _tabs = StatefulShellRoute.indexedStack(
  builder: (context, state, navigationShell) =>
      AppShell(navigationShell: navigationShell),
  branches: [
    StatefulShellBranch(routes: [_page(AppRoutes.feed)]),
    StatefulShellBranch(routes: [_page(AppRoutes.map)]),
    StatefulShellBranch(routes: [_page(AppRoutes.dashboard)]),
  ],
);

/// Route vers une page encore vide.
GoRoute _page(String path, {List<RouteBase> routes = const []}) => GoRoute(
  path: path,
  builder: (context, state) => PlaceholderPage(path: state.uri.path),
  routes: routes,
);
