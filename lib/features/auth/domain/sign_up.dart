import '../../../core/error/failure.dart';
import 'auth_repository.dart';
import 'credentials.dart';

/// Crée un compte par email et mot de passe, puis connecte l'utilisateur.
///
/// Lève une [ValidationFailure] (`email` ou `password`) sans appel réseau si
/// la saisie est invalide.
final class SignUp {
  const SignUp(this._repository);

  final AuthRepository _repository;

  Future<void> call({required String email, required String password}) async {
    final trimmedEmail = email.trim();
    if (!isValidEmail(trimmedEmail)) throw const ValidationFailure('email');
    if (!isValidNewPassword(password)) {
      throw const ValidationFailure('password');
    }
    await _repository.signUp(email: trimmedEmail, password: password);
  }
}
