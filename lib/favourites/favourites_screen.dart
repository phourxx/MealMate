import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../meals/meal_detail_screen.dart';
import '../shared/meal_grid.dart';
import '../shared/state_views.dart';
import 'favourites_store.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favourites = ref.watch(favouritesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: favourites.isEmpty
          ? const EmptyView(
              message: 'No favourites yet. Tap ♡ on a meal to save it here.',
              icon: Icons.favorite_border,
            )
          : MealGrid(
              meals: favourites,
              onTap: (meal) => openMealDetail(context, meal.id),
            ),
    );
  }
}
