import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../preferences/shared_preferences_provider.dart';

/// Thème choisi par l'utilisateur (système / clair / sombre), persisté dans
/// `shared_preferences` pour être disponible avant la connexion.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  /// Clé de stockage. Valeurs : `system`, `light`, `dark` (= `ThemeMode.name`,
  /// mêmes valeurs que `users/{uid}.preferences.themeMode`).
  static const storageKey = 'themeMode';

  @override
  ThemeMode build() {
    final stored = ref.watch(sharedPreferencesProvider).getString(storageKey);
    return ThemeMode.values.asNameMap()[stored] ?? ThemeMode.system;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(storageKey, mode.name);
  }
}
