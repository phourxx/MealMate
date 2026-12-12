import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../favourites/favourites_store.dart';
import '../meals/meal_models.dart';
import 'meal_image.dart';

class MealCard extends ConsumerWidget {
  const MealCard({super.key, required this.meal, required this.onTap});

  final MealSummary meal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MealImage(url: meal.thumbUrl),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: FavouriteButton(meal: meal, filled: true),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Text(
                meal.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Heart toggle shared by cards and the detail screen.
class FavouriteButton extends ConsumerWidget {
  const FavouriteButton({super.key, required this.meal, this.filled = false});

  final MealSummary meal;

  /// Draws a filled circle behind the icon, for use on top of photos.
  final bool filled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavourite = ref.watch(isFavouriteProvider(meal.id));
    final colors = Theme.of(context).colorScheme;
    final button = IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
      color: isFavourite ? colors.primary : null,
      onPressed: () => ref.read(favouritesProvider.notifier).toggle(meal),
    );
    if (!filled) return button;
    return IconButton.filledTonal(
      tooltip: button.tooltip,
      icon: button.icon,
      color: button.color,
      onPressed: button.onPressed,
    );
  }
}
