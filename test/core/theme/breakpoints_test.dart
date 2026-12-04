import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:spotshare/core/theme/breakpoints.dart';

void main() {
  group('WindowSizeClass.fromWidth', () {
    test('compact sous 600', () {
      expect(WindowSizeClass.fromWidth(360), WindowSizeClass.compact);
      expect(WindowSizeClass.fromWidth(599.9), WindowSizeClass.compact);
    });

    test('medium de 600 inclus à 840 exclu', () {
      expect(WindowSizeClass.fromWidth(600), WindowSizeClass.medium);
      expect(WindowSizeClass.fromWidth(839.9), WindowSizeClass.medium);
    });

    test('expanded à partir de 840', () {
      expect(WindowSizeClass.fromWidth(840), WindowSizeClass.expanded);
      expect(WindowSizeClass.fromWidth(1280), WindowSizeClass.expanded);
    });
  });

  testWidgets('context.windowSizeClass lit la largeur de la fenêtre', (
    tester,
  ) async {
    late WindowSizeClass sizeClass;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(size: Size(700, 1000)),
        child: Builder(
          builder: (context) {
            sizeClass = context.windowSizeClass;
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(sizeClass, WindowSizeClass.medium);
  });
}
