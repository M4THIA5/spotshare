import 'package:cloud_firestore/cloud_firestore.dart';

import '../error/failure.dart';

/// Conversion d'une erreur Firestore en [Failure] métier.
///
/// Codes : https://firebase.google.com/docs/reference/kotlin/com/google/firebase/firestore/FirebaseFirestoreException.Code
extension FirestoreFailure on FirebaseException {
  Failure toFailure() {
    return switch (code) {
      'unavailable' || 'deadline-exceeded' => const NetworkFailure(),
      'permission-denied' || 'unauthenticated' => const PermissionFailure(),
      'not-found' => const NotFoundFailure(),
      _ => const UnknownFailure(),
    };
  }
}
