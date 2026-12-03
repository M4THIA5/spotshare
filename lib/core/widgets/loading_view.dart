import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';

/// Indicateur de chargement centré, pour l'état `loading` d'un `AsyncValue`.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(semanticsLabel: context.l10n.loading),
    );
  }
}
