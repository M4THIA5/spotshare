import '../../spot/domain/spot_category.dart';
import '../domain/theme_preference.dart';
import '../domain/user_preferences.dart';
import '../domain/user_profile.dart';
import 'user_dto.dart';

extension UserDtoMapper on UserDto {
  /// Une préférence inconnue (écrite par une version plus récente de l'app)
  /// est ignorée : elle ne doit pas empêcher d'afficher le profil.
  UserProfile toEntity() {
    final categories = SpotCategory.values.asNameMap();
    return UserProfile(
      id: id,
      displayName: displayName,
      avatarUrl: avatarUrl,
      bio: bio,
      preferences: UserPreferences(
        localeCode: localeCode,
        themePreference:
            ThemePreference.values.asNameMap()[themeMode] ??
            ThemePreference.system,
        favoriteCategories: [
          for (final name in favoriteCategories) ?categories[name],
        ],
      ),
    );
  }
}

extension UserProfileMapper on UserProfile {
  UserDto toDto() {
    return UserDto(
      id: id,
      displayName: displayName,
      avatarUrl: avatarUrl,
      bio: bio,
      localeCode: preferences.localeCode,
      themeMode: preferences.themePreference.name,
      favoriteCategories: [
        for (final category in preferences.favoriteCategories) category.name,
      ],
    );
  }
}
