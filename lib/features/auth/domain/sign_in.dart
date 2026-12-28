import '../../../core/error/failure.dart';
import 'auth_repository.dart';
import 'credentials.dart';

/// Connecte un utilisateur par email et mot de passe.
///
/// Lève une [ValidationFailure] (`email` ou `password`) sans appel réseau si
/// la saisie est invalide.
final class SignIn {
  const SignIn(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) async {
    final trimmedEmail = email.trim();
    if (!isValidEmail(trimmedEmail)) throw const ValidationFailure('email');
    if (password.isEmpty) throw const ValidationFailure('password');
    await _repository.signIn(email: trimmedEmail, password: password);
  }
}
