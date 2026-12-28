import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth_providers.dart';

/// Usage du formulaire d'authentification.
enum AuthMode { signIn, signUp }

/// État de l'envoi du formulaire : au repos, en cours ou en échec.
///
/// Un état par [AuthMode] : une erreur de connexion ne doit pas s'afficher
/// sur la page d'inscription.
final authNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<AuthNotifier, void, AuthMode>(AuthNotifier.new);

class AuthNotifier extends AsyncNotifier<void> {
  AuthNotifier(this.mode);

  final AuthMode mode;

  @override
  FutureOr<void> build() {}

  Future<void> submit({required String email, required String password}) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => switch (mode) {
        AuthMode.signIn => ref.read(signInProvider)(
          email: email,
          password: password,
        ),
        AuthMode.signUp => ref.read(signUpProvider)(
          email: email,
          password: password,
        ),
      },
    );
    // La page a pu être fermée pendant l'appel : le notifier est alors
    // détruit et modifier `state` lèverait une erreur.
    if (ref.mounted) state = result;
  }
}
