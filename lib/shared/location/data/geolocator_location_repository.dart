import 'package:geolocator/geolocator.dart';

import '../../spot/domain/geo_position.dart';
import '../domain/location_repository.dart';

/// [LocationRepository] adossé à `geolocator`.
///
/// Reçoit [GeolocatorPlatform] en paramètre pour être mocké en test
/// (`GeolocatorPlatform.instance` en production).
final class GeolocatorLocationRepository implements LocationRepository {
  const GeolocatorLocationRepository(this._geolocator);

  final GeolocatorPlatform _geolocator;

  /// Repli sans aucune position : centre de Paris.
  static const GeoPosition defaultPosition = (
    latitude: 48.8566,
    longitude: 2.3522,
  );

  static const _settings = LocationSettings(
    accuracy: LocationAccuracy.medium,
    timeLimit: Duration(seconds: 10),
  );

  @override
  Future<GeoPosition> currentPosition() async {
    try {
      if (await _hasPermission()) {
        return _toGeo(
          await _geolocator.getCurrentPosition(locationSettings: _settings),
        );
      }
    } on Exception {
      // Timeout ou erreur du GPS : on se replie ci-dessous.
    }
    return _fallbackPosition();
  }

  Future<bool> _hasPermission() async {
    if (!await _geolocator.isLocationServiceEnabled()) return false;
    var permission = await _geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await _geolocator.requestPermission();
    }
    return permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
  }

  Future<GeoPosition> _fallbackPosition() async {
    try {
      final last = await _geolocator.getLastKnownPosition();
      if (last != null) return _toGeo(last);
    } on Exception {
      // Pas de dernière position accessible : ville par défaut.
    }
    return defaultPosition;
  }

  GeoPosition _toGeo(Position p) =>
      (latitude: p.latitude, longitude: p.longitude);
}
