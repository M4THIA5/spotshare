import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/auth/domain/auth_user.dart';
import 'package:spotshare/features/auth/domain/ensure_user_profile.dart';
import 'package:spotshare/shared/user/domain/user_preferences.dart';
import 'package:spotshare/shared/user/domain/user_profile.dart';
import 'package:spotshare/shared/user/domain/user_repository.dart';

class _MockUserRepository extends Mock implements UserRepository {}

void main() {
  late _MockUserRepository repository;

  UserProfile profileNamed(String name) => UserProfile(
    id: 'u1',
    displayName: name,
    avatarUrl: null,
    bio: '',
    preferences: const UserPreferences(),
  );

  setUp(() {
    repository = _MockUserRepository();
    registerFallbackValue(profileNamed('x'));
    when(() => repository.createProfileIfAbsent(any()))
        .thenAnswer((_) async {});
  });

  // Les règles Firestore refusent un nom hors de 2–40 caractères.
  final cases = <String, (AuthUser, String)>{
    'nom Google': (
      const AuthUser(id: 'u1', email: 'c@b.fr', displayName: ' Camille D. '),
      'Camille D.',
    ),
    'sans nom : partie locale de l’email': (
      const AuthUser(id: 'u1', email: 'camille.d@example.com'),
      'camille.d',
    ),
    'nom Google vide : partie locale de l’email': (
      const AuthUser(id: 'u1', email: 'camille@example.com', displayName: ' '),
      'camille',
    ),
    'nom trop long : coupé à 40 caractères': (
      AuthUser(id: 'u1', displayName: 'a' * 60),
      'a' * 40,
    ),
    'partie locale trop courte : nom par défaut': (
      const AuthUser(id: 'u1', email: 'a@b.fr'),
      'Spotter',
    ),
    'ni nom ni email : nom par défaut': (const AuthUser(id: 'u1'), 'Spotter'),
  };

  cases.forEach((description, data) {
    test(description, () async {
      final (user, expectedName) = data;

      await EnsureUserProfile(repository)(user);

      verify(() => repository.createProfileIfAbsent(profileNamed(expectedName)))
          .called(1);
    });
  });
}
