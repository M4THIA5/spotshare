import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/auth_notifier.dart';
import '../../features/auth/presentation/auth_page.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'not_found_page.dart';
import 'placeholder_page.dart';

/// Routeur de l'app, à passer à `MaterialApp.router(routerConfig: ...)`.
///
/// Chaque feature remplace le [PlaceholderPage] de sa route par sa vraie page.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.feed,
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
