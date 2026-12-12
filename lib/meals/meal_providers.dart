import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'meal_api.dart';
import 'meal_models.dart';

final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

final mealApiProvider =
    Provider<MealApi>((ref) => MealApi(ref.watch(httpClientProvider)));

final categoriesProvider = FutureProvider<List<Category>>(
  (ref) => ref.watch(mealApiProvider).categories(),
);

class SearchQuery extends Notifier<String> {
  @override
  String build() => '';

  void set(String query) => state = query.trim();
}

final searchQueryProvider =
    NotifierProvider<SearchQuery, String>(SearchQuery.new);

/// `null` means "use the first category".
class SelectedCategory extends Notifier<String?> {
  @override
  String? build() => null;

  void select(String name) => state = name;
}

final selectedCategoryProvider =
    NotifierProvider<SelectedCategory, String?>(SelectedCategory.new);

final mealGridProvider = FutureProvider<List<MealSummary>>((ref) async {
  final api = ref.watch(mealApiProvider);
  final query = ref.watch(searchQueryProvider);
  if (query.isNotEmpty) return api.search(query);

  final selected = ref.watch(selectedCategoryProvider);
  final category =
      selected ?? (await ref.watch(categoriesProvider.future)).firstOrNull?.name;
  if (category == null) return const [];
  return api.byCategory(category);
});

final mealDetailProvider = FutureProvider.autoDispose
    .family<MealDetail, String>((ref, id) => ref.watch(mealApiProvider).lookup(id));
