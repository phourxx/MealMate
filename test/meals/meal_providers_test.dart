import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/meals/meal_providers.dart';

import '../support/fake_meal_db.dart';

void main() {
  late FakeMealDb db;
  late ProviderContainer c;

  setUp(() {
    db = FakeMealDb();
    c = ProviderContainer.test(
        overrides: [httpClientProvider.overrideWithValue(db.client)]);
    c.listen(mealGridProvider, (_, _) {});
  });

  Future<List<String>> gridNames() async =>
      (await c.read(mealGridProvider.future)).map((m) => m.name).toList();

  test('grid defaults to first category', () async {
    expect(await gridNames(), ['Beef Wellington']);
    expect(db.requests.last, 'filter.php?c=Beef');
  });

  test('selecting a category reloads grid', () async {
    await gridNames();
    c.read(selectedCategoryProvider.notifier).select('Chicken');
    expect(await gridNames(), ['Chicken Curry']);
    expect(db.requests.last, 'filter.php?c=Chicken');
  });

  test('non-empty query searches instead', () async {
    c.read(searchQueryProvider.notifier).set('pie');
    expect(await gridNames(), ['Apple Pie']);
    expect(db.requests.last, 'search.php?s=pie');
  });

  test('query is stored trimmed', () {
    c.read(searchQueryProvider.notifier).set('  pie ');
    expect(c.read(searchQueryProvider), 'pie');
  });

  test('whitespace-only query falls back to category', () async {
    c.read(searchQueryProvider.notifier).set('   ');
    expect(await gridNames(), ['Beef Wellington']);
    expect(db.requests.where((r) => r.startsWith('search.php')), isEmpty);
  });

  test('clearing the query returns to the selected category', () async {
    c.read(selectedCategoryProvider.notifier).select('Chicken');
    c.read(searchQueryProvider.notifier).set('pie');
    await gridNames();
    c.read(searchQueryProvider.notifier).set('');
    expect(await gridNames(), ['Chicken Curry']);
  });

  test('invalidating mealDetailProvider refetches (retry)', () async {
    c.listen(mealDetailProvider('52772'), (_, _) {});
    final first = await c.read(mealDetailProvider('52772').future);
    expect(first.summary.name, 'Teriyaki Chicken Casserole');
    c.invalidate(mealDetailProvider('52772'));
    await c.read(mealDetailProvider('52772').future);
    expect(db.requests.where((r) => r == 'lookup.php?i=52772').length, 2);
  });
}
