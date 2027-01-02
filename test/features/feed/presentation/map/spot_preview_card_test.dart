import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/features/feed/presentation/map/widgets/spot_preview_card.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixture.dart';

void main() {
  final spot = spotFixture(
    id: '42',
    title: 'Belvédère',
    category: SpotCategory.viewpoint,
    ratingSum: 9,
    ratingCount: 2,
  );

  Future<void> pumpCard(
    WidgetTester tester, {
    VoidCallback? onOpen,
    VoidCallback? onClose,
  }) {
    return tester.pumpApp(
      SpotPreviewCard(
        spot: spot,
        onOpen: onOpen ?? () {},
        onClose: onClose ?? () {},
      ),
    );
  }

  testWidgets('affiche titre, catégorie et note moyenne', (tester) async {
    await pumpCard(tester);

    expect(find.text('Belvédère'), findsOneWidget);
    expect(find.text('Point de vue'), findsOneWidget);
    expect(find.text('4,5 / 5'), findsOneWidget);
  });

  testWidgets('partage le tag Hero de l\'image avec la fiche lieu', (
    tester,
  ) async {
    await pumpCard(tester);

    final hero = tester.widget<Hero>(find.byType(Hero));
    expect(hero.tag, 'spot-image-42');
  });

  testWidgets('« Voir la fiche » appelle onOpen', (tester) async {
    var opened = 0;
    await pumpCard(tester, onOpen: () => opened++);

    await tester.tap(find.text('Voir la fiche'));

    expect(opened, 1);
  });

  testWidgets('le bouton fermer appelle onClose', (tester) async {
    var closed = 0;
    await pumpCard(tester, onClose: () => closed++);

    await tester.tap(find.byTooltip("Fermer l'aperçu"));

    expect(closed, 1);
  });
}
