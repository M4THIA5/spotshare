import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spacing.dart';
import '../../../../../shared/spot/domain/spot_category.dart';
import '../../../../../shared/spot/presentation/spot_category_label.dart';
import '../../../domain/search_radius.dart';
import '../map_providers.dart';

/// Filtres superposés à la carte : rayon puis catégorie.
class MapFilters extends StatelessWidget {
  const MapFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _RadiusSelector(),
        SizedBox(height: Spacing.s),
        _CategoryFilterBar(),
      ],
    );
  }
}

class _RadiusSelector extends ConsumerWidget {
  const _RadiusSelector();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final radius = ref.watch(mapFilterProvider.select((f) => f.radius));
    return Semantics(
      label: context.l10n.mapRadiusLabel,
      child: SegmentedButton<SearchRadius>(
        showSelectedIcon: false,
        segments: [
          for (final r in SearchRadius.values)
            ButtonSegment(
              value: r,
              label: Text(context.l10n.mapRadiusKm(r.kilometers)),
            ),
        ],
        selected: {radius},
        onSelectionChanged: (selection) =>
            ref.read(mapFilterProvider.notifier).setRadius(selection.single),
      ),
    );
  }
}

/// Puces de catégorie, défilables horizontalement ; « Toutes » en tête.
class _CategoryFilterBar extends ConsumerWidget {
  const _CategoryFilterBar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final selected = ref.watch(mapFilterProvider.select((f) => f.category));
    final notifier = ref.read(mapFilterProvider.notifier);
    final options = <(SpotCategory?, String)>[
      (null, l10n.categoryAll),
      for (final c in SpotCategory.values) (c, c.label(l10n)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Spacing.s),
      child: Row(
        children: [
          for (final (category, label) in options)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Spacing.xs),
              child: ChoiceChip(
                label: Text(label),
                selected: category == selected,
                onSelected: (_) => notifier.setCategory(category),
              ),
            ),
        ],
      ),
    );
  }
}
