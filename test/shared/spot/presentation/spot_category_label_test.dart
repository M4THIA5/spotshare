import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/l10n/app_localizations_en.dart';
import 'package:spotshare/l10n/app_localizations_fr.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';
import 'package:spotshare/shared/spot/presentation/spot_category_label.dart';

void main() {
  final fr = AppLocalizationsFr();
  final en = AppLocalizationsEn();

  test('chaque catégorie a son libellé traduit (FR)', () {
    expect(SpotCategory.cafe.label(fr), 'Café');
    expect(SpotCategory.viewpoint.label(fr), 'Point de vue');
    expect(SpotCategory.streetArt.label(fr), 'Street art');
    expect(SpotCategory.restaurant.label(fr), 'Restaurant');
    expect(SpotCategory.park.label(fr), 'Parc');
  });

  test('le libellé suit la langue', () {
    expect(SpotCategory.viewpoint.label(en), 'Viewpoint');
    expect(SpotCategory.park.label(en), 'Park');
  });
}
