/// Chemins de l'app, identiques à ceux des liens profonds.
///
/// Toujours naviguer avec ces constantes :
/// `context.push(AppRoutes.spotDetail(id))`.
abstract final class AppRoutes {
  static const login = '/login';
  static const register = '/register';

  // Onglets.
  static const feed = '/';
  static const map = '/map';
  static const dashboard = '/dashboard';

  static const newSpot = '/spots/new';
  static const editProfile = '/profile/edit';
  static const settings = '/settings';

  static String spotDetail(String id) => '/spots/$id';
  static String editSpot(String id) => '/spots/$id/edit';
}
