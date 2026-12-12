import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../shared/meal_card.dart';
import '../shared/meal_image.dart';
import '../shared/state_views.dart';
import 'meal_models.dart';
import 'meal_providers.dart';

class MealDetailScreen extends ConsumerWidget {
  const MealDetailScreen({super.key, required this.mealId});

  final String mealId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(mealDetailProvider(mealId));
    return detail.view(
      loading: Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error) => Scaffold(
        appBar: AppBar(),
        body: ErrorView(
          error: error,
          onRetry: () => ref.invalidate(mealDetailProvider(mealId)),
        ),
      ),
      data: (meal) => Scaffold(body: _MealDetailBody(meal: meal)),
    );
  }
}

class _MealDetailBody extends StatelessWidget {
  const _MealDetailBody({required this.meal});

  final MealDetail meal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final summary = meal.summary;
    final tags = [summary.category, summary.area].whereType<String>();
    final youtube = meal.youtubeUrl;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 300,
          // Tonal background keeps the arrow readable over dark photos.
          leading: Center(
            child: IconButton.filledTonal(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
          actions: [FavouriteButton(meal: summary, filled: true)],
          flexibleSpace: FlexibleSpaceBar(
            background: MealImage(url: summary.thumbUrl),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          sliver: SliverList.list(
            children: [
              Text(summary.name, style: theme.textTheme.headlineSmall),
              if (tags.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: [for (final tag in tags) Chip(label: Text(tag))],
                ),
              ],
              if (youtube != null) ...[
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerLeft,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text('Watch on YouTube'),
                    onPressed: () => launchUrl(
                      Uri.parse(youtube),
                      mode: LaunchMode.externalApplication,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text('Ingredients', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final ingredient in meal.ingredients)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 8, right: 12),
                        child: Icon(Icons.circle,
                            size: 6, color: theme.colorScheme.primary),
                      ),
                      Expanded(
                        child: Text(
                          '${ingredient.measure} ${ingredient.name}'.trim(),
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 24),
              Text('Instructions', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              for (final (i, step) in meal.steps.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 14,
                        child: Text('${i + 1}',
                            style: theme.textTheme.labelLarge),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(step, style: theme.textTheme.bodyLarge),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

void openMealDetail(BuildContext context, String mealId) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => MealDetailScreen(mealId: mealId)),
  );
}
