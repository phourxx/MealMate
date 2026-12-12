import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/favourites/favourites_store.dart';
import 'package:mealmate/meals/meal_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/prefs.dart';

const a = MealSummary(
    id: 'a', name: 'Apple Pie', thumbUrl: 'https://img/a.jpg', area: 'British');
const b = MealSummary(id: 'b', name: 'Bibimbap', thumbUrl: 'https://img/b.jpg');

void main() {
  late SharedPreferences prefs;
  setUp(() async => prefs = await mockPrefs());

  List<String> ids(c) =>
      (c.read(favouritesProvider) as List<MealSummary>).map((m) => m.id).toList();

  test('starts empty', () {
    expect(makeContainer(prefs).read(favouritesProvider), isEmpty);
  });

  test('toggle adds newest first, toggle again removes', () {
    final c = makeContainer(prefs);
    final n = c.read(favouritesProvider.notifier);
    n.toggle(a);
    n.toggle(b);
    expect(ids(c), ['b', 'a']);
    n.toggle(a);
    expect(ids(c), ['b']);
  });

  test('adding the same meal twice keeps one copy', () {
    final c = makeContainer(prefs);
    c.read(favouritesProvider.notifier)
      ..add(a)
      ..add(a);
    expect(ids(c), ['a']);
  });

  test('remove deletes by id', () {
    final c = makeContainer(prefs);
    c.read(favouritesProvider.notifier)
      ..add(a)
      ..add(b)
      ..remove('a');
    expect(ids(c), ['b']);
  });

  test('persists across a fresh container (app restart)', () {
    makeContainer(prefs).read(favouritesProvider.notifier).add(a);
    final restored = makeContainer(prefs).read(favouritesProvider).single;
    expect([restored.name, restored.thumbUrl, restored.area],
        ['Apple Pie', 'https://img/a.jpg', 'British']);
  });

  test('corrupt stored JSON loads as empty', () async {
    final bad = await mockPrefs({'favourites_v1': '{not json'});
    expect(makeContainer(bad).read(favouritesProvider), isEmpty);
  });

  test('stored JSON of the wrong shape loads as empty', () async {
    final bad = await mockPrefs({'favourites_v1': '{"id":"a"}'});
    expect(makeContainer(bad).read(favouritesProvider), isEmpty);
  });

  test('stored value of the wrong type loads as empty', () async {
    final bad = await mockPrefs({'favourites_v1': <String>['a']});
    expect(makeContainer(bad).read(favouritesProvider), isEmpty);
  });

  test('isFavouriteProvider tracks changes', () {
    final c = makeContainer(prefs);
    c.listen(isFavouriteProvider('a'), (_, _) {});
    expect(c.read(isFavouriteProvider('a')), false);
    c.read(favouritesProvider.notifier).add(a);
    expect(c.read(isFavouriteProvider('a')), true);
  });
}
