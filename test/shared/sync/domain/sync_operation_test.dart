import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/shared/spot/domain/spot_draft.dart';
import 'package:spotshare/shared/sync/domain/sync_operation.dart';

/// Même usage que le `SyncService` : un `switch` exhaustif sans `default`.
String describe(SyncOperation operation) => switch (operation) {
  CreateSpotOperation(:final draft) => 'create ${draft.id}',
  UpdateSpotOperation(:final draft) => 'update ${draft.id}',
  AddCommentOperation(:final commentId) => 'comment $commentId',
  DeleteCommentOperation(:final commentId) => 'uncomment $commentId',
  SetRatingOperation(:final value) => 'rate $value',
  SetFavoriteOperation(:final isFavorite) => 'favorite $isFavorite',
};

void main() {
  final createdAt = DateTime.utc(2026, 12, 4, 10);

  test('switch exhaustif sur chaque type d’opération', () {
    final operations = <SyncOperation>[
      CreateSpotOperation(
        id: 'op1',
        userId: 'alice',
        createdAt: createdAt,
        draft: const SpotDraft(id: 's1'),
      ),
      UpdateSpotOperation(
        id: 'op2',
        userId: 'alice',
        createdAt: createdAt,
        draft: const SpotDraft(id: 's1'),
      ),
      AddCommentOperation(
        id: 'op3',
        userId: 'alice',
        createdAt: createdAt,
        spotId: 's1',
        commentId: 'c1',
        text: 'Super',
      ),
      DeleteCommentOperation(
        id: 'op4',
        userId: 'alice',
        createdAt: createdAt,
        spotId: 's1',
        commentId: 'c1',
      ),
      SetRatingOperation(
        id: 'op5',
        userId: 'alice',
        createdAt: createdAt,
        spotId: 's1',
        value: 4,
      ),
      SetFavoriteOperation(
        id: 'op6',
        userId: 'alice',
        createdAt: createdAt,
        spotId: 's1',
        isFavorite: true,
      ),
    ];

    expect(operations.map(describe), [
      'create s1',
      'update s1',
      'comment c1',
      'uncomment c1',
      'rate 4',
      'favorite true',
    ]);
  });

  test('attempts vaut 0 par défaut', () {
    final operation = SetFavoriteOperation(
      id: 'op',
      userId: 'alice',
      createdAt: createdAt,
      spotId: 's1',
      isFavorite: false,
    );

    expect(operation.attempts, 0);
  });

  test('égalité par valeur', () {
    AddCommentOperation comment(String text) => AddCommentOperation(
      id: 'op',
      userId: 'alice',
      createdAt: createdAt,
      spotId: 's1',
      commentId: 'c1',
      text: text,
    );

    expect(comment('a'), comment('a'));
    expect(comment('a').hashCode, comment('a').hashCode);
    expect(comment('a'), isNot(comment('b')));
  });

  test('même action de deux comptes différents : pas égales', () {
    SetRatingOperation rating(String userId) => SetRatingOperation(
      id: 'op',
      userId: userId,
      createdAt: createdAt,
      spotId: 's1',
      value: 4,
    );

    expect(rating('alice'), rating('alice'));
    expect(rating('alice'), isNot(rating('bob')));
  });

  test('deux types différents ne sont jamais égaux', () {
    const draft = SpotDraft(id: 's1');

    expect(
      CreateSpotOperation(
        id: 'op',
        userId: 'alice',
        createdAt: createdAt,
        draft: draft,
      ),
      isNot(
        UpdateSpotOperation(
          id: 'op',
          userId: 'alice',
          createdAt: createdAt,
          draft: draft,
        ),
      ),
    );
  });

  test('une note hors de 1–5 est refusée', () {
    expect(
      () => SetRatingOperation(
        id: 'op',
        userId: 'alice',
        createdAt: createdAt,
        spotId: 's1',
        value: 6,
      ),
      throwsA(isA<AssertionError>()),
    );
  });
}
