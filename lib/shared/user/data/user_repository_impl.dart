import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/error/failure.dart';
import '../../../core/firebase/firestore_failure.dart';
import '../domain/user_profile.dart';
import '../domain/user_repository.dart';
import 'user_mapper.dart';
import 'user_remote_data_source.dart';

final class UserRepositoryImpl implements UserRepository {
  /// Paramètre privé nommé (Dart 3.10+) : appelé `remote:`.
  const UserRepositoryImpl({required this._remote});

  final UserRemoteDataSource _remote;

  @override
  Future<void> createProfileIfAbsent(UserProfile profile) async {
    try {
      await _remote.createUserIfAbsent(profile.toDto());
    } on FirebaseException catch (e) {
      throw e.toFailure();
    } on Exception {
      throw const UnknownFailure();
    }
  }

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    try {
      await for (final dto in _remote.watchUser(uid)) {
        yield dto?.toEntity();
      }
    } on FirebaseException catch (e) {
      throw e.toFailure();
    } on Exception {
      throw const UnknownFailure();
    }
  }
}
