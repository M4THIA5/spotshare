# UI transverse

- Thème Material 3 clair/sombre généré depuis une couleur source ; `ThemeMode` choisi par l'utilisateur (`système` / `clair` / `sombre`), persisté. Aucune couleur ni taille de texte en dur hors de `core/theme/`.
- Localisation FR/EN par ARB (`lib/l10n/app_fr.arb`, `app_en.arb`) ; aucune chaîne visible en dur ; locale persistée dans `shared_preferences` et recopiée dans `users/{uid}.preferences.localeCode`.
- Découpage : `build()` ≤ 80 lignes, widgets extraits en classes (pas de méthodes `_buildX()`), `const` partout.
- Animations : `Hero` (tag `spot-image-<id>`) entre feed / carte et fiche lieu ; `AnimatedSwitcher` entre états async.
- Responsive : breakpoints `compact < 600 ≤ medium < 840 ≤ expanded`. Tablette : `NavigationRail` au lieu de `NavigationBar`, fiche lieu en deux colonnes, feed + détail côte à côte en paysage. `SafeArea` partout.

## Décisions liées

- [ADR-0006](../adr/0006-material-ui.md) — Package `material_ui`
