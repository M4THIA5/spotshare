import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/spacing.dart';
import 'auth_notifier.dart';
import 'widgets/auth_form.dart';

/// Page de connexion ou d'inscription, selon [mode].
class AuthPage extends ConsumerWidget {
  const AuthPage({required this.mode, super.key});

  final AuthMode mode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    // Envoi réussi : l'utilisateur est connecté, direction le feed.
    ref.listen(authNotifierProvider(mode), (previous, next) {
      final succeeded =
          (previous?.isLoading ?? false) && !next.isLoading && !next.hasError;
      if (succeeded) context.go(AppRoutes.feed);
    });

    final (title, switchLabel, switchRoute) = switch (mode) {
      AuthMode.signIn => (
        l10n.signInTitle,
        l10n.goToSignUp,
        AppRoutes.register,
      ),
      AuthMode.signUp => (l10n.signUpTitle, l10n.goToSignIn, AppRoutes.login),
    };
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Spacing.l),
            child: ConstrainedBox(
              // Sur tablette, le formulaire garde une largeur de téléphone.
              constraints: const BoxConstraints(maxWidth: Breakpoints.medium),
              child: Column(
                children: [
                  AuthForm(mode: mode),
                  const SizedBox(height: Spacing.m),
                  TextButton(
                    onPressed: () => context.go(switchRoute),
                    child: Text(switchLabel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
