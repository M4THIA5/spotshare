import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/widgets/loading_view.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('affiche un indicateur avec un libellé accessible', (
    tester,
  ) async {
    await tester.pumpApp(const LoadingView());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.bySemanticsLabel('Chargement…'), findsOneWidget);
  });
}
