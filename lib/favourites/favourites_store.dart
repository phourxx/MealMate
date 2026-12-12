import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../meals/meal_models.dart';

const _storageKey = 'favourites_v1';

/// Overridden in `main()` once `SharedPreferences.getInstance()` resolves.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

final favouritesProvider =
    NotifierProvider<FavouritesNotifier, List<MealSummary>>(
        FavouritesNotifier.new);

final isFavouriteProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(favouritesProvider).any((m) => m.id == id),
);

class FavouritesNotifier extends Notifier<List<MealSummary>> {
  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  List<MealSummary> build() {
    try {
      // getString throws if an older build stored another type here.
      final raw = _prefs.getString(_storageKey);
      if (raw == null) return const [];
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => MealSummary.fromJson(e as Map<String, dynamic>))
          .where((m) => m.id.isNotEmpty)
          .toList();
    } on Object {
      return const [];
    }
  }

  void toggle(MealSummary meal) {
    if (state.any((m) => m.id == meal.id)) {
      remove(meal.id);
    } else {
      add(meal);
    }
  }

  void add(MealSummary meal) {
    if (state.any((m) => m.id == meal.id)) return;
    _save([meal, ...state]);
  }

  void remove(String id) => _save(state.where((m) => m.id != id).toList());

  void _save(List<MealSummary> meals) {
    state = meals;
    _prefs.setString(
        _storageKey, jsonEncode(meals.map((m) => m.toJson()).toList()));
  }
}
