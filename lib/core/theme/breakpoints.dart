import 'package:material_ui/material_ui.dart';

/// Largeurs (en dp logiques) où l'on change de mise en page :
/// `compact < 600 ≤ medium < 840 ≤ expanded` (Material 3).
abstract final class Breakpoints {
  static const double medium = 600;
  static const double expanded = 840;
}

/// Classe de taille de la fenêtre : téléphone (`compact`),
/// petite tablette / téléphone en paysage (`medium`), tablette (`expanded`).
enum WindowSizeClass {
  compact,
  medium,
  expanded;

  static WindowSizeClass fromWidth(double width) => switch (width) {
    < Breakpoints.medium => compact,
    < Breakpoints.expanded => medium,
    _ => expanded,
  };
}

/// Raccourci `context.windowSizeClass` (se reconstruit quand la largeur change).
extension WindowSizeClassX on BuildContext {
  WindowSizeClass get windowSizeClass =>
      WindowSizeClass.fromWidth(MediaQuery.sizeOf(this).width);
}
