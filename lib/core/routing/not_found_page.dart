import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import '../theme/spacing.dart';
import 'app_routes.dart';

/// Affichée quand aucune route ne correspond (ex. lien profond erroné).
class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                context.l10n.pageNotFound,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: Spacing.m),
              FilledButton.tonal(
                onPressed: () => context.go(AppRoutes.feed),
                child: Text(context.l10n.backToHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
