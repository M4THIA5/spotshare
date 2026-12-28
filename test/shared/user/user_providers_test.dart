import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/shared/user/domain/user_preferences.dart';
import 'package:spotshare/shared/user/domain/user_profile.dart';
import 'package:spotshare/shared/user/domain/user_repository.dart';
import 'package:spotshare/shared/user/user_providers.dart';

class _MockUserRepository extends Mock implements UserRepository {}

void main() {
  test('userProfileProvider expose le profil de l’uid demandé', () async {
    const profile = UserProfile(
      id: 'u1',
      displayName: 'Camille',
      avatarUrl: null,
      bio: '',
      preferences: UserPreferences(),
    );
    final repository = _MockUserRepository();
    when(() => repository.watchProfile('u1'))
        .thenAnswer((_) => Stream.value(profile));
    final container = ProviderContainer.test(
      overrides: [userRepositoryProvider.overrideWithValue(repository)],
    );
    container.listen(userProfileProvider('u1'), (_, _) {});

    expect(await container.read(userProfileProvider('u1').future), profile);
  });
}
