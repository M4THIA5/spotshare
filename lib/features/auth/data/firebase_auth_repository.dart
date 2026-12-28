import 'package:firebase_auth/firebase_auth.dart';

import '../../../core/error/failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// Session gérée par le SDK Firebase Auth, qui la conserve entre deux
/// lancements et rafraîchit le jeton tout seul.
final class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._auth);

  final FirebaseAuth _auth;

  @override
  Stream<AuthUser?> watchUser() => _auth.authStateChanges().map(
    (user) => user == null
        ? null
        : AuthUser(
            id: user.uid,
            email: user.email,
            displayName: user.displayName,
          ),
  );

  @override
  Future<void> signIn({required String email, required String password}) {
    return _guard(
      () => _auth.signInWithEmailAndPassword(email: email, password: password),
    );
  }

  @override
  Future<void> signUp({required String email, required String password}) {
    return _guard(
      () => _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ),
    );
  }

  /// Exécute [action] en convertissant toute exception en [Failure]. Le code
  /// Firebase est gardé : l'UI en déduit le message.
  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(e.code);
    } on Exception {
      throw const UnknownFailure();
    }
  }
}
