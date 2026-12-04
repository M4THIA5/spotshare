import '../../spot/domain/geo_position.dart';

/// Position de l'appareil (vue carte, éditeur de spot).
abstract interface class LocationRepository {
  /// Position actuelle de l'utilisateur.
  ///
  /// Ne lève jamais : si la localisation est refusée, désactivée ou trop
  /// lente, renvoie la dernière position connue, sinon une ville par défaut.
  Future<GeoPosition> currentPosition();
}
