import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:spotshare/core/firebase/firebase_emulators.dart';

class _MockAuth extends Mock implements FirebaseAuth {}

class _MockFirestore extends Mock implements FirebaseFirestore {}

void main() {
  test('connectFirebaseEmulators : Auth et Firestore pointent vers les ports '
      'de firebase.json', () async {
    final auth = _MockAuth();
    final firestore = _MockFirestore();
    when(() => auth.useAuthEmulator(any(), any())).thenAnswer((_) async {});

    await connectFirebaseEmulators(
      auth: auth,
      firestore: firestore,
      host: '192.168.1.20',
    );

    verify(() => auth.useAuthEmulator('192.168.1.20', 9099)).called(1);
    verify(() => firestore.useFirestoreEmulator('192.168.1.20', 8080))
        .called(1);
  });
}
