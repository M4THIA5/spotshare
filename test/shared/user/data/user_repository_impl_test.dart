import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/shared/user/data/user_dto.dart';
import 'package:spotshare/shared/user/data/user_mapper.dart';
import 'package:spotshare/shared/user/data/user_remote_data_source.dart';
import 'package:spotshare/shared/user/data/user_repository_impl.dart';

class _MockRemote extends Mock implements UserRemoteDataSource {}

const _dto = UserDto(
  id: 'u1',
  displayName: 'Camille',
  avatarUrl: null,
  bio: '',
  localeCode: null,
  themeMode: 'system',
  favoriteCategories: [],
);

void main() {
  late _MockRemote remote;
  late UserRepositoryImpl repository;

  setUpAll(() => registerFallbackValue(_dto));

  setUp(() {
    remote = _MockRemote();
    repository = UserRepositoryImpl(remote: remote);
  });

  test('createProfileIfAbsent transmet le profil', () async {
    when(() => remote.createUserIfAbsent(any())).thenAnswer((_) async {});

    await repository.createProfileIfAbsent(_dto.toEntity());

    final sent =
        verify(() => remote.createUserIfAbsent(captureAny())).captured.single
            as UserDto;
    expect(sent.toJson(), _dto.toJson());
  });

  test('createProfileIfAbsent convertit une erreur en Failure', () {
    when(() => remote.createUserIfAbsent(any()))
        .thenThrow(FirebaseException(plugin: 'firestore', code: 'unavailable'));

    expect(
      repository.createProfileIfAbsent(_dto.toEntity()),
      throwsA(const NetworkFailure()),
    );
  });

  test('watchProfile émet null puis le profil une fois créé', () async {
    when(() => remote.watchUser('u1'))
        .thenAnswer((_) => Stream.fromIterable([null, _dto]));

    final profiles = await repository.watchProfile('u1').toList();

    expect(profiles.map((profile) => profile?.displayName), [null, 'Camille']);
  });

  test('watchProfile convertit une erreur Firestore en Failure', () {
    when(() => remote.watchUser('u1')).thenAnswer(
      (_) => Stream.error(
        FirebaseException(plugin: 'firestore', code: 'permission-denied'),
      ),
    );

    expect(
      repository.watchProfile('u1'),
      emitsError(const PermissionFailure()),
    );
  });

  test('watchProfile convertit toute autre exception en UnknownFailure', () {
    when(() => remote.watchUser('u1'))
        .thenAnswer((_) => Stream.error(const FormatException()));

    expect(repository.watchProfile('u1'), emitsError(const UnknownFailure()));
  });
}
