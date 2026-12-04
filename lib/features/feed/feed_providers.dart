import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/spot/spot_providers.dart';
import 'domain/watch_nearby_spots.dart';

/// Composition root de la feature `feed` : seul fichier qui câble les use
/// cases sur leurs repositories.
final watchNearbySpotsProvider = Provider<WatchNearbySpots>(
  (ref) => WatchNearbySpots(ref.watch(spotRepositoryProvider)),
);
