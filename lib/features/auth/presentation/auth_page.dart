import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/l10n.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/breakpoints.dart';
import '../../../core/theme/spacing.dart';
import 'auth_notifier.dart';
import 'widgets/auth_form.dart';

/// Page de connexion ou d'inscription, selon [mode].
///
/// Ne navigue pas après un succès : la connexion change `authStateProvider`,
/// et le routeur redirige (`core/routing/auth_redirect.dart`).
class AuthPage extends StatelessWidget {
  const AuthPage({required this.mode, super.key});

  final AuthMode mode;

  /// Garde les paramètres de l'URL (`from`) d'une page à l'autre.
  void _switchTo(BuildContext context, String route) {
    final uri = GoRouterState.of(context).uri;
    context.go(uri.replace(path: route).toString());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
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
                    onPressed: () => _switchTo(context, switchRoute),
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
