import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../shared/meal_grid.dart';
import '../shared/state_views.dart';
import 'app_error.dart';
import 'meal_detail_screen.dart';
import 'meal_providers.dart';

const _searchDebounce = Duration(milliseconds: 400);

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;
  bool _fetchingRandom = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String text) {
    setState(() {}); // Show or hide the clear button.
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce,
        () => ref.read(searchQueryProvider.notifier).set(text));
  }

  void _clearSearch() {
    _debounce?.cancel();
    _searchController.clear();
    setState(() {});
    ref.read(searchQueryProvider.notifier).set('');
  }

  Future<void> _surpriseMe() async {
    setState(() => _fetchingRandom = true);
    try {
      final meal = await ref.read(mealApiProvider).random();
      if (mounted) openMealDetail(context, meal.summary.id);
    } on AppError catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _fetchingRandom = false);
    }
  }

  void _retry() {
    ref.invalidate(categoriesProvider);
    ref.invalidate(mealGridProvider);
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final grid = ref.watch(mealGridProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('MealMate'),
        actions: [
          IconButton(
            tooltip: 'Surprise me',
            onPressed: _fetchingRandom ? null : _surpriseMe,
            icon: _fetchingRandom
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.casino_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search meals...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: _clearSearch,
                      ),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          _CategoryChips(
            searching: query.isNotEmpty,
            onSelected: _clearSearch,
          ),
          Expanded(
            child: grid.view(
              loading: const LoadingGrid(),
              error: (error) => ErrorView(error: error, onRetry: _retry),
              data: (meals) => meals.isEmpty
                  ? EmptyView(message: "No meals found for '$query'")
                  : RefreshIndicator(
                      onRefresh: () => ref.refresh(mealGridProvider.future),
                      child: MealGrid(
                        meals: meals,
                        onTap: (meal) => openMealDetail(context, meal.id),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips({required this.searching, required this.onSelected});

  /// While searching, no category is highlighted.
  final bool searching;

  /// Called after a chip is tapped; Home clears any search here.
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    if (categories.isEmpty) return const SizedBox(height: 8);
    final selected =
        ref.watch(selectedCategoryProvider) ?? categories.first.name;

    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final name = categories[i].name;
          return ChoiceChip(
            label: Text(name),
            selected: !searching && name == selected,
            onSelected: (_) {
              ref.read(selectedCategoryProvider.notifier).select(name);
              onSelected();
            },
          );
        },
      ),
    );
  }
}
