import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/firebase/firebase_providers.dart';
import 'data/firebase_auth_repository.dart';
import 'domain/auth_repository.dart';
import 'domain/auth_user.dart';
import 'domain/sign_in.dart';
import 'domain/sign_up.dart';

/// Typé par l'interface pour être surchargé en test.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(ref.watch(firebaseAuthProvider)),
);

final signInProvider = Provider<SignIn>(
  (ref) => SignIn(ref.watch(authRepositoryProvider)),
);

final signUpProvider = Provider<SignUp>(
  (ref) => SignUp(ref.watch(authRepositoryProvider)),
);

/// Utilisateur connecté, `null` si personne.
///
/// Pas d'`autoDispose` : la session concerne toute l'app, pas un écran.
final authStateProvider = StreamProvider<AuthUser?>(
  (ref) => ref.watch(authRepositoryProvider).watchUser(),
);
