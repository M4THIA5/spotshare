/// Document `users/{uid}` (voir `docs/backend.md` §4.3), sous deux formes :
/// - [UserDto.fromFirestore] / [toFirestore] : document Firestore ;
/// - [toJson] / [UserDto.fromJson] : JSON simple pour la table locale
///   `cached_users`.
///
/// Un champ absent d'un ancien document reçoit une valeur par défaut au lieu
/// de faire échouer la lecture. Les dates du document ne sont pas lues : rien
/// ne les affiche.
final class UserDto {
  const UserDto({
    required this.id,
    required this.displayName,
    required this.avatarUrl,
    required this.bio,
    required this.localeCode,
    required this.themeMode,
    required this.favoriteCategories,
  });

  factory UserDto.fromFirestore(String id, Map<String, dynamic> data) {
    final preferences =
        data['preferences'] as Map<String, dynamic>? ?? const {};
    return UserDto(
      id: id,
      displayName: data['displayName'] as String? ?? '',
      avatarUrl: data['avatarUrl'] as String?,
      bio: data['bio'] as String? ?? '',
      localeCode: preferences['localeCode'] as String?,
      themeMode: preferences['themeMode'] as String? ?? 'system',
      favoriteCategories: _stringList(preferences['favoriteCategories']),
    );
  }

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      avatarUrl: json['avatarUrl'] as String?,
      bio: json['bio'] as String,
      localeCode: json['localeCode'] as String?,
      themeMode: json['themeMode'] as String,
      favoriteCategories: _stringList(json['favoriteCategories']),
    );
  }

  final String id;
  final String displayName;
  final String? avatarUrl;
  final String bio;
  final String? localeCode;

  /// Nom d'une valeur de `ThemePreference` (`"system"`…).
  final String themeMode;

  /// Noms de valeurs de `SpotCategory` (`"streetArt"`…).
  final List<String> favoriteCategories;

  /// Champs écrits dans Firestore. Sans [id] (c'est le nom du document) ni
  /// dates (posées par la data source avec l'heure du serveur).
  Map<String, dynamic> toFirestore() {
    return {
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'preferences': {
        'localeCode': localeCode,
        'themeMode': themeMode,
        'favoriteCategories': favoriteCategories,
      },
    };
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'displayName': displayName,
      'avatarUrl': avatarUrl,
      'bio': bio,
      'localeCode': localeCode,
      'themeMode': themeMode,
      'favoriteCategories': favoriteCategories,
    };
  }
}

List<String> _stringList(Object? value) {
  return value is List ? value.cast<String>().toList() : const [];
}
