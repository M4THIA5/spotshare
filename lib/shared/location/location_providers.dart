import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import 'data/geolocator_location_repository.dart';
import 'domain/location_repository.dart';

/// Typé par l'interface pour être surchargé en test.
final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => GeolocatorLocationRepository(GeolocatorPlatform.instance),
);
