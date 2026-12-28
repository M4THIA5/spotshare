import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/l10n.dart';

/// Champ mot de passe avec un bouton pour l'afficher ou le masquer.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.isNew,
    required this.validator,
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;

  /// `true` à l'inscription : le téléphone propose de générer un mot de passe
  /// au lieu de remplir un mot de passe enregistré.
  final bool isNew;
  final FormFieldValidator<String> validator;

  /// Touche « OK » du clavier.
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return TextFormField(
      controller: widget.controller,
      obscureText: _obscured,
      textInputAction: TextInputAction.done,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      validator: widget.validator,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      decoration: InputDecoration(
        labelText: l10n.authPassword,
        suffixIcon: IconButton(
          tooltip: _obscured ? l10n.authShowPassword : l10n.authHidePassword,
          icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      ),
    );
  }
}
