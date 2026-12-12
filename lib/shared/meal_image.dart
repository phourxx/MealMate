import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Long-lived so favourite photos still show offline.
final mealImageCache = CacheManager(Config(
  'mealmate_images',
  stalePeriod: const Duration(days: 365),
  maxNrOfCacheObjects: 1000,
));

final mealImageCacheProvider =
    Provider<BaseCacheManager>((ref) => mealImageCache);

class MealImage extends ConsumerWidget {
  const MealImage({super.key, required this.url, this.fit = BoxFit.cover});

  final String url;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(color: colors.surfaceContainerHighest);
    if (url.isEmpty) return _fallback(colors);
    return CachedNetworkImage(
      imageUrl: url,
      cacheManager: ref.watch(mealImageCacheProvider),
      fit: fit,
      placeholder: (_, _) => placeholder,
      errorWidget: (_, _, _) => _fallback(colors),
    );
  }

  Widget _fallback(ColorScheme colors) => ColoredBox(
        color: colors.surfaceContainerHighest,
        child: Center(
          child: Icon(Icons.restaurant, color: colors.onSurfaceVariant),
        ),
      );
}
