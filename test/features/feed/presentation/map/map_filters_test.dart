import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/feed/domain/search_radius.dart';
import 'package:spotshare/features/feed/presentation/map/map_providers.dart';
import 'package:spotshare/features/feed/presentation/map/widgets/map_filters.dart';
import 'package:spotshare/shared/spot/domain/spot_category.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  MapFilter readFilter(WidgetTester tester) {
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MapFilters)),
    );
    return container.read(mapFilterProvider);
  }

  testWidgets('propose les rayons 1, 5 et 20 km', (tester) async {
    await tester.pumpApp(const MapFilters());

    expect(find.text('1 km'), findsOneWidget);
    expect(find.text('5 km'), findsOneWidget);
    expect(find.text('20 km'), findsOneWidget);
  });

  testWidgets('choisir un rayon met à jour le filtre', (tester) async {
    await tester.pumpApp(const MapFilters());

    await tester.tap(find.text('20 km'));
    await tester.pump();

    expect(readFilter(tester).radius, SearchRadius.km20);
  });

  testWidgets('choisir une catégorie puis « Toutes »', (tester) async {
    await tester.pumpApp(const MapFilters());

    await tester.tap(find.text('Café'));
    await tester.pump();
    expect(readFilter(tester).category, SpotCategory.cafe);

    await tester.tap(find.text('Toutes'));
    await tester.pump();
    expect(readFilter(tester).category, isNull);
  });
}
