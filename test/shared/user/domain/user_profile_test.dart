import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/user/domain/theme_preference.dart';
import 'package:spotshare/shared/user/domain/user_preferences.dart';
import 'package:spotshare/shared/user/domain/user_profile.dart';

// Pas de `const` : deux instances distinctes, sinon l'égalité serait triviale.
UserProfile _profile({List<SpotCategory>? favoriteCategories}) {
  return UserProfile(
    id: 'u1',
    displayName: 'Camille',
    avatarUrl: 'https://res.cloudinary.com/x/avatar',
    bio: 'Chasseuse de cafés',
    preferences: UserPreferences(
      localeCode: 'fr',
      themePreference: ThemePreference.dark,
      favoriteCategories: favoriteCategories ?? [SpotCategory.cafe],
    ),
  );
}

void main() {
  group('UserProfile', () {
    test('égalité par valeur, préférences comprises', () {
      expect(_profile(), _profile());
      expect(_profile().hashCode, _profile().hashCode);
      expect(
        _profile(),
        isNot(_profile(favoriteCategories: [SpotCategory.park])),
      );
    });

    test('copyWith remplace les seuls champs fournis', () {
      final updated = _profile().copyWith(displayName: 'Cam');

      expect(updated.displayName, 'Cam');
      expect(updated.copyWith(displayName: 'Camille'), _profile());
    });

    test('copyWith peut retirer l’avatar', () {
      expect(_profile().copyWith(avatarUrl: () => null).avatarUrl, isNull);
    });
  });

  group('UserPreferences', () {
    test('par défaut : langue et thème du système, aucune catégorie', () {
      const preferences = UserPreferences();

      expect(preferences.localeCode, isNull);
      expect(preferences.themePreference, ThemePreference.system);
      expect(preferences.favoriteCategories, isEmpty);
    });

    test('copyWith peut revenir à la langue du système', () {
      final preferences = _profile().preferences;

      final updated = preferences.copyWith(localeCode: () => null);

      expect(updated.localeCode, isNull);
      expect(updated.themePreference, ThemePreference.dark);
    });
  });

  test('ThemePreference a les mêmes noms que ThemeMode', () {
    expect(
      ThemePreference.values.map((value) => value.name),
      ThemeMode.values.map((value) => value.name),
    );
  });
}
