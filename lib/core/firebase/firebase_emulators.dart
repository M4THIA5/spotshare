import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Ports déclarés dans `firebase.json` (section `emulators`).
const _authPort = 9099;
const _firestorePort = 8080;

/// Branche Auth et Firestore sur les émulateurs locaux.
///
/// À appeler dans `main`, juste après `Firebase.initializeApp` et avant toute
/// autre utilisation de Firebase.
Future<void> connectFirebaseEmulators({
  required FirebaseAuth auth,
  required FirebaseFirestore firestore,
  required String host,
}) async {
  await auth.useAuthEmulator(host, _authPort);
  firestore.useFirestoreEmulator(host, _firestorePort);
}
