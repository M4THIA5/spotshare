import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/l10n/failure_message.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/spacing.dart';
import '../../domain/credentials.dart';
import '../auth_notifier.dart';
import 'password_field.dart';

/// Champs email et mot de passe, erreur éventuelle et bouton d'envoi.
class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({required this.mode, super.key});

  final AuthMode mode;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    ref
        .read(authNotifierProvider(widget.mode).notifier)
        .submit(email: _email.text, password: _password.text);
  }

  String? _validateEmail(String? value) =>
      isValidEmail((value ?? '').trim()) ? null : context.l10n.authInvalidEmail;

  String? _validatePassword(String? value) {
    final password = value ?? '';
    return switch (widget.mode) {
      AuthMode.signIn when password.isEmpty =>
        context.l10n.authPasswordRequired,
      AuthMode.signUp when !isValidNewPassword(password) =>
        context.l10n.authPasswordTooShort(minPasswordLength),
      _ => null,
    };
  }

  @override
  Widget build(BuildContext context) {
    final submission = ref.watch(authNotifierProvider(widget.mode));
    return AutofillGroup(
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              decoration: InputDecoration(labelText: context.l10n.authEmail),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              autofillHints: const [AutofillHints.email],
              validator: _validateEmail,
            ),
            const SizedBox(height: Spacing.m),
            PasswordField(
              controller: _password,
              isNew: widget.mode == AuthMode.signUp,
              validator: _validatePassword,
              onSubmitted: submission.isLoading ? null : _submit,
            ),
            if (submission.error case final Failure failure
                when !submission.isLoading)
              _FailureText(failure),
            const SizedBox(height: Spacing.l),
            _SubmitButton(
              mode: widget.mode,
              onPressed: submission.isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}

class _FailureText extends StatelessWidget {
  const _FailureText(this.failure);

  final Failure failure;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: Spacing.m),
      child: Text(
        failure.message(context.l10n),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}

/// Bouton d'envoi ; [onPressed] `null` = envoi en cours.
class _SubmitButton extends StatelessWidget {
  const _SubmitButton({required this.mode, required this.onPressed});

  final AuthMode mode;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final label = switch (mode) {
      AuthMode.signIn => context.l10n.signIn,
      AuthMode.signUp => context.l10n.signUp,
    };
    return FilledButton(
      onPressed: onPressed,
      child: onPressed == null
          ? SizedBox.square(
              dimension: Spacing.m,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                semanticsLabel: context.l10n.loading,
              ),
            )
          : Text(label),
    );
  }
}
