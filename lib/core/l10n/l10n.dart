import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

/// Raccourci `context.l10n.maCle` pour les chaînes traduites (ARB FR/EN).
extension L10nX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
