import '../../../core/l10n/l10n.dart';
import '../domain/spot_category.dart';

/// Libellé traduit d'une [SpotCategory] (filtres, fiche lieu, éditeur).
///
/// `switch` exhaustif : ajouter une catégorie sans la traduire ici est une
/// erreur de compilation.
extension SpotCategoryLabelX on SpotCategory {
  String label(AppLocalizations l10n) => switch (this) {
    SpotCategory.cafe => l10n.categoryCafe,
    SpotCategory.viewpoint => l10n.categoryViewpoint,
    SpotCategory.streetArt => l10n.categoryStreetArt,
    SpotCategory.restaurant => l10n.categoryRestaurant,
    SpotCategory.park => l10n.categoryPark,
  };
}
