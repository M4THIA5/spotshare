import '../../spot/domain/spot_category.dart';
import 'theme_preference.dart';

/// Préférences enregistrées dans le profil, donc communes à tous les
/// appareils de l'utilisateur.
final class UserPreferences {
  /// Sans argument : préférences d'un nouveau compte.
  const UserPreferences({
    this.localeCode,
    this.themePreference = ThemePreference.system,
    this.favoriteCategories = const [],
  });

  /// `"fr"`, `"en"`, ou `null` pour suivre la langue du système.
  final String? localeCode;
  final ThemePreference themePreference;
  final List<SpotCategory> favoriteCategories;

  /// [localeCode] est une fonction pour distinguer « ne pas changer »
  /// (argument absent) de « remettre à `null` » (`localeCode: () => null`).
  UserPreferences copyWith({
    String? Function()? localeCode,
    ThemePreference? themePreference,
    List<SpotCategory>? favoriteCategories,
  }) {
    return UserPreferences(
      localeCode: localeCode == null ? this.localeCode : localeCode(),
      themePreference: themePreference ?? this.themePreference,
      favoriteCategories: favoriteCategories ?? this.favoriteCategories,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is UserPreferences &&
      other.localeCode == localeCode &&
      other.themePreference == themePreference &&
      _listEquals(other.favoriteCategories, favoriteCategories);

  @override
  int get hashCode => Object.hash(
    localeCode,
    themePreference,
    Object.hashAll(favoriteCategories),
  );
}

bool _listEquals(List<SpotCategory> a, List<SpotCategory> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
