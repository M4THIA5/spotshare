import 'app_routes.dart';

/// Paramètre d'URL qui garde la page demandée pendant la connexion.
const _fromParameter = 'from';

const _publicPaths = {AppRoutes.login, AppRoutes.register};

/// Où envoyer l'utilisateur qui demande [location] ; `null` = le laisser
/// passer.
///
/// - Non connecté, page privée : `/login?from=<page demandée>`.
/// - Connecté, page de connexion ou d'inscription : la page demandée au
///   départ, sinon le feed.
String? authRedirect({required bool isSignedIn, required Uri location}) {
  final isPublic = _publicPaths.contains(location.path);
  if (isSignedIn) {
    if (!isPublic) return null;
    return location.queryParameters[_fromParameter] ?? AppRoutes.feed;
  }
  if (isPublic) return null;
  return Uri(
    path: AppRoutes.login,
    queryParameters: {_fromParameter: location.toString()},
  ).toString();
}
