import 'package:material_ui/material_ui.dart';

/// Thèmes Material 3 de l'app, générés depuis une seule couleur source.
///
/// Seul endroit où une couleur est écrite en dur : partout ailleurs, lire
/// `Theme.of(context).colorScheme`.
abstract final class AppTheme {
  /// Couleur source : `ColorScheme.fromSeed` en dérive toute la palette.
  static const Color seedColor = Color(0xFF00897B);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: seedColor,
      brightness: brightness,
    );
    return ThemeData(colorScheme: colorScheme);
  }
}
