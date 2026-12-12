import 'package:flutter/material.dart';

import '../meals/meal_models.dart';
import 'meal_card.dart';

const _gridDelegate = SliverGridDelegateWithFixedCrossAxisCount(
  crossAxisCount: 2,
  mainAxisSpacing: 12,
  crossAxisSpacing: 12,
  childAspectRatio: 0.78,
);

const _gridPadding = EdgeInsets.all(16);

class MealGrid extends StatelessWidget {
  const MealGrid({super.key, required this.meals, required this.onTap});

  final List<MealSummary> meals;
  final void Function(MealSummary) onTap;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: _gridPadding,
      gridDelegate: _gridDelegate,
      itemCount: meals.length,
      itemBuilder: (_, i) =>
          MealCard(meal: meals[i], onTap: () => onTap(meals[i])),
    );
  }
}

class LoadingGrid extends StatelessWidget {
  const LoadingGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: _gridPadding,
      gridDelegate: _gridDelegate,
      itemCount: 6,
      itemBuilder: (_, _) => Card(
        key: const ValueKey('skeleton-card'),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: ColoredBox(color: colors.surfaceContainerHighest)),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 48, 16),
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
