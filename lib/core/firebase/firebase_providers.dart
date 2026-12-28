import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Instances Firebase injectées dans les data sources.
///
/// Passer par ces providers plutôt que par `.instance` permet de les
/// surcharger en test. `Firebase.initializeApp` doit déjà avoir été appelé
/// (dans `main`).
final firebaseAuthProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);
