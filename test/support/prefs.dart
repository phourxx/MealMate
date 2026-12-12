import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:mealmate/favourites/favourites_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<SharedPreferences> mockPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(values);
  return SharedPreferences.getInstance();
}

ProviderContainer makeContainer(SharedPreferences prefs,
        {List<Override> overrides = const []}) =>
    ProviderContainer.test(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      ...overrides,
    ]);
