import '../../../shared/user/domain/user_preferences.dart';
import '../../../shared/user/domain/user_profile.dart';
import '../../../shared/user/domain/user_repository.dart';
import 'auth_user.dart';

/// Crée le profil public d'un utilisateur à sa première connexion.
///
/// Sans effet si le profil existe : peut être rejoué à chaque lancement.
final class EnsureUserProfile {
  const EnsureUserProfile(this._repository);

  final UserRepository _repository;

  /// Limites imposées par `firestore.rules`.
  static const _minNameLength = 2;
  static const _maxNameLength = 40;

  /// Quand ni le nom ni l'email ne donnent un nom valide (ex. `a@b.fr`).
  static const _defaultName = 'Spotter';

  Future<void> call(AuthUser user) {
    return _repository.createProfileIfAbsent(
      UserProfile(
        id: user.id,
        displayName: _initialName(user),
        avatarUrl: null,
        bio: '',
        preferences: const UserPreferences(),
      ),
    );
  }

  /// Nom Google, sinon ce qui précède le `@` de l'email.
  String _initialName(AuthUser user) {
    final candidates = [user.displayName, user.email?.split('@').first];
    for (final candidate in candidates) {
      final name = candidate?.trim() ?? '';
      if (name.length < _minNameLength) continue;
      return name.length <= _maxNameLength
          ? name
          : name.substring(0, _maxNameLength);
    }
    return _defaultName;
  }
}
