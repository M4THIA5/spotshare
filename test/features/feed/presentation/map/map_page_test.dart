import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/theme/app_theme.dart';
import 'package:spotshare/core/widgets/loading_view.dart';
import 'package:spotshare/features/feed/presentation/map/map_page.dart';
import 'package:spotshare/features/feed/presentation/map/map_providers.dart';
import 'package:spotshare/shared/spot/domain/geo_position.dart';
import 'package:spotshare/shared/spot/domain/spot.dart';

import '../../../../helpers/pump_app.dart';
import '../../../../helpers/spot_fixture.dart';

void main() {
  const GeoPosition here = (latitude: 48.8566, longitude: 2.3522);
  final spots = [
    spotFixture(id: '1', title: 'Café des Arts'),
    spotFixture(
      id: '2',
      title: 'Parc Monceau',
      position: (latitude: 48.8796, longitude: 2.3090),
    ),
  ];

  Future<void> pumpMap(
    WidgetTester tester, {
    Future<GeoPosition>? position,
    // Fabrique : Riverpod ré-écoute le flux à chaque relance automatique.
    Stream<List<Spot>> Function()? nearby,
    ThemeMode themeMode = ThemeMode.light,
  }) async {
    await tester.pumpApp(
      const MapPage(),
      themeMode: themeMode,
      overrides: [
        userPositionProvider.overrideWith(
          (ref) => position ?? Future.value(here),
        ),
        nearbySpotsProvider.overrideWith(
          (ref) => nearby?.call() ?? Stream.value(spots),
        ),
      ],
    );
    // Position puis flux de spots, puis fin de l'AnimatedSwitcher.
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('chargement tant que la position est inconnue', (tester) async {
    await pumpMap(tester, position: Completer<GeoPosition>().future);

    expect(find.byType(LoadingView), findsOneWidget);
  });

  testWidgets('un marqueur par spot proche', (tester) async {
    await pumpMap(tester);

    expect(find.byKey(const ValueKey('marker-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('marker-2')), findsOneWidget);
  });

  testWidgets('tap sur un marqueur : aperçu du spot', (tester) async {
    await pumpMap(tester);

    await tester.tap(find.byKey(const ValueKey('marker-2')));
    await tester.pumpAndSettle();

    expect(find.text('Parc Monceau'), findsOneWidget);
    expect(find.text('Voir la fiche'), findsOneWidget);
  });

  testWidgets('thème sombre, tablette : aperçu sans débordement', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 1200);
    addTearDown(tester.view.reset);
    await pumpMap(tester, themeMode: ThemeMode.dark);

    await tester.tap(find.byKey(const ValueKey('marker-2')));
    await tester.pumpAndSettle();

    expect(find.text('Voir la fiche'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('message si aucun spot dans le rayon', (tester) async {
    await pumpMap(tester, nearby: () => Stream.value(const []));

    expect(find.text('Aucun spot dans ce rayon'), findsOneWidget);
  });

  testWidgets('erreur de chargement des spots', (tester) async {
    await pumpMap(tester, nearby: () => Stream.error(const NetworkFailure()));

    expect(find.text('Hors connexion'), findsOneWidget);
  });

  testWidgets('affiche l\'attribution OpenStreetMap', (tester) async {
    await pumpMap(tester);

    expect(find.text('© contributeurs OpenStreetMap'), findsOneWidget);
  });

  testWidgets('attribution : petit téléphone, thème sombre', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await pumpMap(tester, themeMode: ThemeMode.dark);

    final background = tester.widget<ColoredBox>(
      find
          .ancestor(
            of: find.text('© contributeurs OpenStreetMap'),
            matching: find.byType(ColoredBox),
          )
          .first,
    );
    expect(background.color, AppTheme.dark.colorScheme.surface);
    expect(tester.takeException(), isNull);
  });
}
