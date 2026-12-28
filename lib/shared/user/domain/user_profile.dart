import 'user_preferences.dart';

/// Profil public d'un utilisateur.
///
/// Ni l'email (donnée privée) ni le rôle admin (custom claim du jeton) n'y
/// figurent : ils ne concernent que l'utilisateur connecté.
final class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.avatarUrl,
    required this.bio,
    required this.preferences,
  });

  /// `uid` Firebase Auth.
  final String id;
  final String displayName;

  /// URL Cloudinary, `null` si l'utilisateur n'a pas d'avatar.
  final String? avatarUrl;
  final String bio;
  final UserPreferences preferences;

  /// [avatarUrl] est une fonction pour distinguer « ne pas changer »
  /// (argument absent) de « retirer l'avatar » (`avatarUrl: () => null`).
  UserProfile copyWith({
    String? displayName,
    String? Function()? avatarUrl,
    String? bio,
    UserPreferences? preferences,
  }) {
    return UserProfile(
      id: id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl == null ? this.avatarUrl : avatarUrl(),
      bio: bio ?? this.bio,
      preferences: preferences ?? this.preferences,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.id == id &&
      other.displayName == displayName &&
      other.avatarUrl == avatarUrl &&
      other.bio == bio &&
      other.preferences == preferences;

  @override
  int get hashCode => Object.hash(id, displayName, avatarUrl, bio, preferences);
}
