import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/l10n/failure_message.dart';
import '../../../../../core/l10n/l10n.dart';
import '../../../../../shared/spot/domain/spot.dart';

/// État de la recherche des spots, affiché par-dessus la carte : barre de
/// progression, erreur (avec « Réessayer ») ou résultat vide.
class MapStatus extends StatelessWidget {
  const MapStatus({required this.spots, required this.onRetry, super.key});

  final AsyncValue<List<Spot>> spots;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    // Switch sur les champs et non sur le type : pendant une relance
    // automatique, Riverpod renvoie un `AsyncLoading` qui garde l'erreur.
    return switch (spots) {
      AsyncValue(:final error?) => _StatusChip(
        label: (error is Failure ? error : const UnknownFailure()).message(
          context.l10n,
        ),
        onRetry: onRetry,
      ),
      AsyncValue(isLoading: true) => const LinearProgressIndicator(),
      AsyncValue(value: []) => _StatusChip(label: context.l10n.mapNoSpots),
      _ => const SizedBox.shrink(),
    };
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, this.onRetry});

  final String label;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: InputChip(
        label: Text(label),
        onPressed: onRetry,
        avatar: onRetry == null ? null : const Icon(Icons.refresh),
        tooltip: onRetry == null ? null : context.l10n.retry,
      ),
    );
  }
}
