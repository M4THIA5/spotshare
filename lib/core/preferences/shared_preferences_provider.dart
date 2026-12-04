import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Instance de [SharedPreferences] partagée par l'app (thème, langue).
///
/// Chargée de façon asynchrone dans `main` puis injectée par
/// `ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)])`,
/// ce qui permet ensuite des lectures synchrones dans les notifiers.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'sharedPreferencesProvider doit être surchargé dans main (ProviderScope).',
  ),
);
