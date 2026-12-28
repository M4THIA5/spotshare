// `DocumentReference` et consorts sont @sealed : les simuler reste le seul
// moyen de tester la transaction sans émulateur.
// ignore_for_file: subtype_of_sealed_class
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/shared/user/data/user_dto.dart';
import 'package:spotshare/shared/user/data/user_remote_data_source.dart';

typedef _Json = Map<String, dynamic>;

class _MockFirestore extends Mock implements FirebaseFirestore {}

class _MockCollection extends Mock implements CollectionReference<_Json> {}

class _MockDocument extends Mock implements DocumentReference<_Json> {}

class _MockSnapshot extends Mock implements DocumentSnapshot<_Json> {}

class _MockTransaction extends Mock implements Transaction {}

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
  late _MockTransaction transaction;
  late _MockDocument document;
  late _MockSnapshot snapshot;
  late UserRemoteDataSource dataSource;

  setUp(() {
    final firestore = _MockFirestore();
    final users = _MockCollection();
    transaction = _MockTransaction();
    document = _MockDocument();
    snapshot = _MockSnapshot();
    when(() => firestore.collection('users')).thenReturn(users);
    when(() => users.doc('u1')).thenReturn(document);
    when(() => transaction.get(document)).thenAnswer((_) async => snapshot);
    when(() => transaction.set<_Json>(document, any())).thenReturn(transaction);
    // Exécute la transaction reçue, comme le ferait Firestore.
    when(() => firestore.runTransaction<void>(any())).thenAnswer(
      (call) => (call.positionalArguments.single as TransactionHandler<void>)(
        transaction,
      ),
    );
    dataSource = UserRemoteDataSource(firestore);
  });

  test('profil absent : créé avec les dates du serveur', () async {
    when(() => snapshot.exists).thenReturn(false);

    await dataSource.createUserIfAbsent(_dto);

    final data =
        verify(() => transaction.set<_Json>(document, captureAny()))
                .captured
                .single
            as _Json;
    expect(data, {
      ..._dto.toFirestore(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  test('profil existant : jamais écrasé', () async {
    when(() => snapshot.exists).thenReturn(true);

    await dataSource.createUserIfAbsent(_dto);

    verify(() => transaction.get(document)).called(1);
    verifyNever(() => transaction.set<_Json>(document, any()));
  });
}
