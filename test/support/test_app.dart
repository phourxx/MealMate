import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/favourites/favourites_store.dart';
import 'package:mealmate/meals/meal_providers.dart';
import 'package:mealmate/shared/meal_image.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_meal_db.dart';

/// Image cache that never loads, so widget tests make no platform calls.
class NoImageCache extends Fake implements CacheManager {
  @override
  Stream<FileResponse> getFileStream(String url,
          {String? key, Map<String, String>? headers, bool withProgress = false}) =>
      const Stream.empty();
}

/// Overrides every outside dependency of the app with a fake.
List<Override> fakeDependencies(SharedPreferences prefs, [FakeMealDb? db]) => [
      sharedPreferencesProvider.overrideWithValue(prefs),
      httpClientProvider.overrideWithValue((db ?? FakeMealDb()).client),
      mealImageCacheProvider.overrideWithValue(NoImageCache()),
    ];

/// Wraps [child] with the app's providers, using fakes for every outside
/// dependency.
Widget testApp(
  Widget child, {
  required SharedPreferences prefs,
  FakeMealDb? db,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    retry: (_, _) => null,
    overrides: [...fakeDependencies(prefs, db), ...overrides],
    child: MaterialApp(home: child),
  );
}
