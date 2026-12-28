import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/features/auth/auth_providers.dart';
import 'package:spotshare/features/auth/domain/auth_repository.dart';
import 'package:spotshare/features/auth/domain/auth_user.dart';
import 'package:spotshare/shared/user/domain/user_preferences.dart';
import 'package:spotshare/shared/user/domain/user_profile.dart';
import 'package:spotshare/shared/user/domain/user_repository.dart';
import 'package:spotshare/shared/user/user_providers.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

class _MockUserRepository extends Mock implements UserRepository {}

const _profile = UserProfile(
  id: 'u1',
  displayName: 'camille',
  avatarUrl: null,
  bio: '',
  preferences: UserPreferences(),
);

void main() {
  late _MockUserRepository users;

  Future<void> runSetup(AuthUser? user) async {
    final auth = _MockAuthRepository();
    when(auth.watchUser).thenAnswer((_) => Stream.value(user));
    final container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(auth),
        userRepositoryProvider.overrideWithValue(users),
      ],
    );
    container.listen(profileSetupProvider, (_, _) {});
    await container.read(profileSetupProvider.future);
  }

  setUpAll(() => registerFallbackValue(_profile));

  setUp(() {
    users = _MockUserRepository();
    when(() => users.createProfileIfAbsent(any())).thenAnswer((_) async {});
  });

  test('connexion : le profil est créé s’il manque', () async {
    await runSetup(const AuthUser(id: 'u1', email: 'camille@example.com'));

    verify(() => users.createProfileIfAbsent(_profile)).called(1);
  });

  test('personne de connecté : rien à créer', () async {
    await runSetup(null);

    verifyNever(() => users.createProfileIfAbsent(any()));
  });
}
