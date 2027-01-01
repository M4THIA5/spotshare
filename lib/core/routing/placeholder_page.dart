import 'package:material_ui/material_ui.dart';

/// Page vide provisoire : affiche seulement son chemin.
/// À supprimer quand toutes les features auront branché leurs pages.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.path, super.key});

  final String path;

  @override
  Widget build(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text(path)));
}
