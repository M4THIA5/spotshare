import 'package:cloud_firestore/cloud_firestore.dart';

import 'user_dto.dart';

/// Accès aux documents `users/{uid}` de Firestore.
///
/// Laisse passer les exceptions Firebase : leur conversion en `Failure` est
/// le travail du repository.
///
/// Classe ouverte (pas `final`) pour être simulée avec `mocktail` en test.
class UserRemoteDataSource {
  const UserRemoteDataSource(this._firestore);

  final FirebaseFirestore _firestore;

  /// Émet `null` tant que le document n'existe pas.
  Stream<UserDto?> watchUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserDto.fromFirestore(doc.id, data);
    });
  }
}
