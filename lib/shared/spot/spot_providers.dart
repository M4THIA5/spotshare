import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'domain/spot_repository.dart';

/// Typé par l'interface pour être surchargé en test.
///
/// Câblé sur `SpotRepositoryImpl` en FE1b, une fois `firestoreProvider` (S7)
/// et `localDatabaseProvider` (S5) disponibles.
final spotRepositoryProvider = Provider<SpotRepository>(
  (ref) => throw UnimplementedError('FE1b : spotRepositoryProvider'),
);
