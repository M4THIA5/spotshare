import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/spacing.dart';
import '../../../../core/widgets/error_view.dart';
import '../../../../core/widgets/loading_view.dart';
import '../../../../shared/spot/domain/geo_position.dart';
import 'map_providers.dart';
import 'widgets/map_filters.dart';
import 'widgets/map_status.dart';
import 'widgets/spot_preview_card.dart';
import 'widgets/spots_map.dart';

/// Onglet « Carte » (`/map`) : spots à proximité de l'utilisateur.
class MapPage extends ConsumerWidget {
  const MapPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(userPositionProvider);
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: switch (position) {
          AsyncData(:final value) => _NearbyMap(center: value),
          AsyncError(:final error) => ErrorView(
            failure: error is Failure ? error : const UnknownFailure(),
            onRetry: () => ref.invalidate(userPositionProvider),
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

/// Carte une fois la position connue, avec filtres, état et aperçu.
class _NearbyMap extends ConsumerWidget {
  const _NearbyMap({required this.center});

  final GeoPosition center;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spots = ref.watch(nearbySpotsProvider);
    final radius = ref.watch(mapFilterProvider.select((f) => f.radius));
    final selected = ref.watch(selectedSpotProvider);
    final selection = ref.read(selectedSpotProvider.notifier);
    return Stack(
      children: [
        SpotsMap(
          center: center,
          radius: radius,
          // Pendant un rechargement, on garde les marqueurs précédents.
          spots: spots.value ?? const [],
          onSpotTap: selection.select,
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.s),
            child: Column(
              children: [
                const MapFilters(),
                const SizedBox(height: Spacing.s),
                MapStatus(
                  spots: spots,
                  onRetry: () => ref.invalidate(nearbySpotsProvider),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Spacing.s),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: switch (selected) {
                  final spot? => SpotPreviewCard(
                    key: ValueKey(spot.id),
                    spot: spot,
                    onOpen: () => context.push(AppRoutes.spotDetail(spot.id)),
                    onClose: selection.clear,
                  ),
                  null => const SizedBox.shrink(),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
