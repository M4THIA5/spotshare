/// Thème choisi par l'utilisateur, enregistré dans son profil.
///
/// Équivalent en Dart pur du `ThemeMode` de Flutter, que `domain` n'a pas le
/// droit d'importer. Mêmes noms de valeurs : `ThemeMode.values.byName(x.name)`.
enum ThemePreference { system, light, dark }
