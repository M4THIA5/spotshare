import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/l10n/l10n.dart';
import '../../../../../core/theme/spacing.dart';
import '../../../../../shared/spot/domain/spot.dart';
import '../../../../../shared/spot/presentation/spot_category_label.dart';

/// Aperçu d'un spot affiché après un tap sur son marqueur.
class SpotPreviewCard extends StatelessWidget {
  const SpotPreviewCard({
    required this.spot,
    required this.onOpen,
    required this.onClose,
    super.key,
  });

  final Spot spot;
  final VoidCallback onOpen;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Row(
          children: [
            _CoverThumbnail(spot: spot),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(Spacing.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      spot.title,
                      style: textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(spot.category.label(l10n), style: textTheme.bodySmall),
                    Text(
                      l10n.ratingAverage(spot.averageRating()),
                      style: textTheme.bodySmall,
                    ),
                    TextButton(
                      onPressed: onOpen,
                      child: Text(l10n.mapOpenSpot),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              onPressed: onClose,
              tooltip: l10n.mapClosePreview,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// Miniature de couverture, partagée par `Hero` avec la fiche lieu.
class _CoverThumbnail extends StatelessWidget {
  const _CoverThumbnail({required this.spot});

  static const _size = 112.0;

  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: colors.surfaceContainerHighest,
      child: Icon(Icons.place, color: colors.onSurfaceVariant),
    );
    return SizedBox.square(
      dimension: _size,
      child: Hero(
        tag: 'spot-image-${spot.id}',
        // TODO(FE3): URL Cloudinary transformée à la taille de la miniature.
        child: switch (spot.coverUrl) {
          final url? => CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            errorWidget: (_, _, _) => placeholder,
          ),
          null => placeholder,
        },
      ),
    );
  }
}
