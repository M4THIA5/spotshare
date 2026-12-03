import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/l10n/l10n.dart';

/// Monte [widget] dans le même environnement que l'app :
/// `ProviderScope` (avec [overrides]), localisations FR/EN et thème.
///
/// Usage : `await tester.pumpApp(const MonWidget(), overrides: [...]);`
extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    List<Override> overrides = const [],
    Locale locale = const Locale('fr'),
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          // TODO(S3): remplacer par AppTheme.light / AppTheme.dark.
          theme: ThemeData(brightness: Brightness.light),
          darkTheme: ThemeData(brightness: Brightness.dark),
          themeMode: themeMode,
          home: Scaffold(body: widget),
        ),
      ),
    );
  }
}
