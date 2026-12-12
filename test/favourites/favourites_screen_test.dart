import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/favourites/favourites_screen.dart';
import 'package:mealmate/shared/meal_card.dart';

import '../support/fake_meal_db.dart';
import '../support/prefs.dart';
import '../support/test_app.dart';

final saved = jsonEncode([
  {'id': '9', 'name': 'Saved Lasagne', 'thumbUrl': 'https://img/9.jpg'}
]);

void main() {
  testWidgets('empty favourites shows hint', (tester) async {
    await tester.pumpWidget(
        testApp(const FavouritesScreen(), prefs: await mockPrefs()));
    expect(find.text('No favourites yet. Tap ♡ on a meal to save it here.'),
        findsOneWidget);
  });

  testWidgets('lists saved favourites without network', (tester) async {
    final db = FakeMealDb()..offline = true;
    await tester.pumpWidget(testApp(const FavouritesScreen(),
        prefs: await mockPrefs({'favourites_v1': saved}), db: db));
    await tester.pumpAndSettle();
    expect(find.text('Saved Lasagne'), findsOneWidget);
    expect(db.requests, isEmpty);
  });

  testWidgets('unhearting removes the card immediately', (tester) async {
    await tester.pumpWidget(testApp(const FavouritesScreen(),
        prefs: await mockPrefs({'favourites_v1': saved})));
    await tester.tap(find.byTooltip('Remove from favourites'));
    await tester.pump();
    expect(find.byType(MealCard), findsNothing);
    expect(find.text('No favourites yet. Tap ♡ on a meal to save it here.'),
        findsOneWidget);
  });
}
