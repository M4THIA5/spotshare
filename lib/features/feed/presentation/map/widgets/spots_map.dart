import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spacing.dart';
import '../../../../../shared/spot/domain/geo_position.dart';
import '../../../../../shared/spot/domain/spot.dart';
import '../../../domain/search_radius.dart';

/// Carte OpenStreetMap centrée sur [center] : cercle du rayon de recherche
/// et marqueurs des [spots], regroupés en clusters quand ils se chevauchent.
class SpotsMap extends StatelessWidget {
  const SpotsMap({
    required this.center,
    required this.radius,
    required this.spots,
    required this.onSpotTap,
    super.key,
  });

  final GeoPosition center;
  final SearchRadius radius;
  final List<Spot> spots;
  final ValueChanged<Spot> onSpotTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final centerPoint = LatLng(center.latitude, center.longitude);
    return FlutterMap(
      // Nouveau rayon → nouvelle carte, recentrée et au bon zoom.
      key: ValueKey(radius),
      options: MapOptions(
        initialCenter: centerPoint,
        initialZoom: _zoomFor(radius),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'fr.spotshare.app',
        ),
        CircleLayer(
          circles: [
            CircleMarker(
              point: centerPoint,
              radius: radius.kilometers * 1000,
              useRadiusInMeter: true,
              color: colors.primary.withValues(alpha: 0.08),
              borderColor: colors.primary,
              borderStrokeWidth: 1,
            ),
          ],
        ),
        MarkerClusterLayerWidget(
          options: MarkerClusterLayerOptions(
            maxClusterRadius: 60,
            size: const Size.square(_SpotMarker.size),
            markers: [
              for (final spot in spots)
                Marker(
                  point: LatLng(
                    spot.position.latitude,
                    spot.position.longitude,
                  ),
                  width: _SpotMarker.size,
                  height: _SpotMarker.size,
                  child: _SpotMarker(spot: spot, onTap: () => onSpotTap(spot)),
                ),
            ],
            builder: (context, markers) => _ClusterBadge(count: markers.length),
          ),
        ),
        const _OsmAttribution(),
      ],
    );
  }

  /// Zoom qui fait tenir le cercle du rayon sur un écran de téléphone.
  static double _zoomFor(SearchRadius radius) => switch (radius) {
    SearchRadius.km1 => 14,
    SearchRadius.km5 => 12,
    SearchRadius.km20 => 10,
  };
}

/// Attribution obligatoire des tuiles OSM.
///
/// Remplace `SimpleAttributionWidget` de `flutter_map`, qui lit le thème de
/// `flutter/material` (et non `material_ui`) et déborde sur petit écran.
class _OsmAttribution extends StatelessWidget {
  const _OsmAttribution();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomRight,
        child: ColoredBox(
          color: theme.colorScheme.surface,
          child: Padding(
            padding: const EdgeInsets.all(Spacing.xs),
            child: Text(
              context.l10n.mapAttribution,
              style: theme.textTheme.bodySmall,
            ),
          ),
        ),
      ),
    );
  }
}

class _SpotMarker extends StatelessWidget {
  const _SpotMarker({required this.spot, required this.onTap});

  static const size = 44.0;

  final Spot spot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      key: ValueKey('marker-${spot.id}'),
      onPressed: onTap,
      tooltip: spot.title,
      padding: EdgeInsets.zero,
      icon: Icon(
        Icons.location_on,
        size: size,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class _ClusterBadge extends StatelessWidget {
  const _ClusterBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: colors.primary, shape: BoxShape.circle),
      child: Center(
        child: Text(
          '$count',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: colors.onPrimary),
        ),
      ),
    );
  }
}
