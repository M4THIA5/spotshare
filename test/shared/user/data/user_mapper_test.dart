import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/user/data/user_dto.dart';
import 'package:spotshare/shared/user/data/user_mapper.dart';
import 'package:spotshare/shared/user/domain/theme_preference.dart';
import 'package:spotshare/shared/user/domain/user_preferences.dart';
import 'package:spotshare/shared/user/domain/user_profile.dart';

UserDto _dto({
  String themeMode = 'dark',
  List<String> favoriteCategories = const ['cafe', 'streetArt'],
}) {
  return UserDto(
    id: 'u1',
    displayName: 'Camille',
    avatarUrl: 'https://res.cloudinary.com/x/avatar',
    bio: 'Chasseuse de cafés',
    localeCode: 'fr',
    themeMode: themeMode,
    favoriteCategories: favoriteCategories,
  );
}

void main() {
  test('toEntity convertit tous les champs', () {
    expect(
      _dto().toEntity(),
      const UserProfile(
        id: 'u1',
        displayName: 'Camille',
        avatarUrl: 'https://res.cloudinary.com/x/avatar',
        bio: 'Chasseuse de cafés',
        preferences: UserPreferences(
          localeCode: 'fr',
          themePreference: ThemePreference.dark,
          favoriteCategories: [SpotCategory.cafe, SpotCategory.streetArt],
        ),
      ),
    );
  });

  test('thème inconnu : retombe sur le système', () {
    final profile = _dto(themeMode: 'sepia').toEntity();

    expect(profile.preferences.themePreference, ThemePreference.system);
  });

  test('catégorie inconnue : ignorée, les autres sont gardées', () {
    final profile = _dto(favoriteCategories: ['museum', 'park']).toEntity();

    expect(profile.preferences.favoriteCategories, [SpotCategory.park]);
  });

  test('toDto : aller-retour sans perte', () {
    expect(_dto().toEntity().toDto().toJson(), _dto().toJson());
  });
}
