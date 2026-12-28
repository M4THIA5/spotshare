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

  /// Crée le document s'il n'existe pas. La transaction garantit qu'un profil
  /// existant n'est jamais écrasé, même avec deux appareils connectés en même
  /// temps.
  Future<void> createUserIfAbsent(UserDto dto) {
    final document = _firestore.collection('users').doc(dto.id);
    return _firestore.runTransaction<void>((transaction) async {
      final snapshot = await transaction.get(document);
      if (snapshot.exists) return;
      transaction.set(document, {
        ...dto.toFirestore(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Émet `null` tant que le document n'existe pas.
  Stream<UserDto?> watchUser(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      final data = doc.data();
      return data == null ? null : UserDto.fromFirestore(doc.id, data);
    });
  }
}
