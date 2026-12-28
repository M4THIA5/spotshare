import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/firebase/firebase_providers.dart';
import 'data/user_remote_data_source.dart';
import 'data/user_repository_impl.dart';
import 'domain/user_profile.dart';
import 'domain/user_repository.dart';

/// Typé par l'interface pour être surchargé en test.
final userRepositoryProvider = Provider<UserRepository>(
  (ref) => UserRepositoryImpl(
    remote: UserRemoteDataSource(ref.watch(firestoreProvider)),
  ),
);

/// Profil d'un utilisateur (auteur d'un spot ou d'un commentaire, soi-même),
/// `null` s'il n'existe pas.
///
/// `family` : un seul abonnement Firestore par `uid`, partagé par tous les
/// widgets qui l'affichent.
final userProfileProvider = StreamProvider.autoDispose
    .family<UserProfile?, String>(
      (ref, uid) => ref.watch(userRepositoryProvider).watchProfile(uid),
    );
