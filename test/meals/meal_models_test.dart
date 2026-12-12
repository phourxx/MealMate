import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/meals/meal_models.dart';

import '../support/fixtures.dart';

void main() {
  test('summary parses partial filter.php shape', () {
    final m = MealSummary.fromJson(
        {'idMeal': '1', 'strMeal': 'Pie', 'strMealThumb': 'u'});
    expect([m.id, m.name, m.thumbUrl, m.category, m.area],
        ['1', 'Pie', 'u', null, null]);
  });

  test('summary parses full meal shape with category and area', () {
    final m = MealSummary.fromJson(mealJson());
    expect([m.id, m.name, m.category, m.area],
        ['52772', 'Teriyaki Chicken Casserole', 'Chicken', 'Japanese']);
  });

  test('summary round-trips through toJson', () {
    final m = MealSummary.fromJson(mealJson());
    expect(MealSummary.fromJson(m.toJson()).toJson(), m.toJson());
    expect(m.toJson()['area'], 'Japanese');
  });

  test('category parses', () {
    final c = Category.fromJson(
        {'idCategory': '1', 'strCategory': 'Beef', 'strCategoryThumb': 't'});
    expect([c.name, c.thumbUrl], ['Beef', 't']);
  });

  test('ingredients skip null, empty and whitespace slots and trim measures',
      () {
    final d = MealDetail.fromJson(mealJson(overrides: {
      'strIngredient1': 'soy sauce',
      'strMeasure1': ' 3/4 cup ',
      'strIngredient2': '  ',
      'strMeasure2': '1',
      'strIngredient3': null,
      'strMeasure3': null,
      'strIngredient4': '',
      'strMeasure4': '',
    }));
    expect(d.ingredients.map((i) => '${i.measure}|${i.name}'),
        ['3/4 cup|soy sauce']);
  });

  test('steps split on line breaks, drop blanks and STEP prefixes', () {
    final d = MealDetail.fromJson(mealJson(overrides: {
      'strInstructions':
          'STEP 1\r\nPreheat oven.\r\n\r\n2. Mix sauce.\nBake 20 min.',
    }));
    expect(d.steps, ['Preheat oven.', 'Mix sauce.', 'Bake 20 min.']);
  });

  test('missing youtube and tags become null and empty', () {
    final d = MealDetail.fromJson(
        mealJson(overrides: {'strYoutube': '', 'strTags': null}));
    expect(d.youtubeUrl, isNull);
    expect(d.tags, isEmpty);
  });

  test('tags split on commas', () {
    final d = MealDetail.fromJson(mealJson());
    expect(d.tags, ['Meat', 'Casserole']);
    expect(d.youtubeUrl, 'https://www.youtube.com/watch?v=4aZr5hZXP_s');
  });

  test('keeps https YouTube links', () {
    for (final url in [
      'https://www.youtube.com/watch?v=abc',
      'https://youtube.com/watch?v=abc',
      'https://m.youtube.com/watch?v=abc',
      'https://youtu.be/abc',
    ]) {
      expect(MealDetail.fromJson(mealJson(overrides: {'strYoutube': url}))
          .youtubeUrl, url);
    }
  });

  test('drops links that are not https YouTube', () {
    for (final url in [
      'http://www.youtube.com/watch?v=abc',
      'https://evil.example/watch?v=abc',
      'https://youtube.com.evil.example/watch',
      'https://notyoutube.com/watch',
      'javascript:alert(1)',
      'tel:+15555550123',
      'intent://scan/#Intent;scheme=zxing;end',
      'not a url',
    ]) {
      expect(
          MealDetail.fromJson(mealJson(overrides: {'strYoutube': url}))
              .youtubeUrl,
          isNull,
          reason: url);
    }
  });
}
