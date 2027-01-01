import 'package:material_ui/material_ui.dart';

import '../error/failure.dart';
import '../l10n/failure_message.dart';
import '../l10n/l10n.dart';
import '../theme/spacing.dart';

/// Affichage centré d'une [Failure] : icône, message traduit et, si
/// [onRetry] est fourni, un bouton « Réessayer ».
class ErrorView extends StatelessWidget {
  const ErrorView({required this.failure, this.onRetry, super.key});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.l),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              failure is NetworkFailure ? Icons.cloud_off : Icons.error_outline,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: Spacing.m),
            Text(
              failure.message(context.l10n),
              style: theme.textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            if (onRetry case final retry?) ...[
              const SizedBox(height: Spacing.m),
              FilledButton.tonal(
                onPressed: retry,
                child: Text(context.l10n.retry),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
