import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:spotshare/core/preferences/shared_preferences_provider.dart';
import 'package:spotshare/core/theme/theme_mode_notifier.dart';

/// Conteneur dont les préférences contiennent [stored] (en mémoire).
Future<(ProviderContainer, SharedPreferences)> createContainer([
  Map<String, Object> stored = const {},
]) async {
  SharedPreferences.setMockInitialValues(stored);
  final prefs = await SharedPreferences.getInstance();
  final container = ProviderContainer.test(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  return (container, prefs);
}

void main() {
  const key = ThemeModeNotifier.storageKey;

  test('par défaut : thème du système', () async {
    final (container, _) = await createContainer();

    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('relit le thème enregistré', () async {
    final (container, _) = await createContainer({key: 'dark'});

    expect(container.read(themeModeProvider), ThemeMode.dark);
  });

  test('valeur inconnue : retombe sur le système', () async {
    final (container, _) = await createContainer({key: 'sepia'});

    expect(container.read(themeModeProvider), ThemeMode.system);
  });

  test('setThemeMode met à jour l’état et le persiste', () async {
    final (container, prefs) = await createContainer();

    await container
        .read(themeModeProvider.notifier)
        .setThemeMode(ThemeMode.light);

    expect(container.read(themeModeProvider), ThemeMode.light);
    expect(prefs.getString(key), 'light');
  });
}
