import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/app_theme.dart';

void main() {
  test('light est un thème Material 3 clair', () {
    expect(AppTheme.light.useMaterial3, isTrue);
    expect(AppTheme.light.colorScheme.brightness, Brightness.light);
  });

  test('dark est un thème Material 3 sombre', () {
    expect(AppTheme.dark.useMaterial3, isTrue);
    expect(AppTheme.dark.colorScheme.brightness, Brightness.dark);
  });

  test('les deux palettes dérivent de la même couleur source', () {
    final light = ColorScheme.fromSeed(seedColor: AppTheme.seedColor);
    final dark = ColorScheme.fromSeed(
      seedColor: AppTheme.seedColor,
      brightness: Brightness.dark,
    );

    expect(AppTheme.light.colorScheme.primary, light.primary);
    expect(AppTheme.dark.colorScheme.primary, dark.primary);
  });
}
