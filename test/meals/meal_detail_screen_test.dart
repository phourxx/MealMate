import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/meals/meal_detail_screen.dart';

import '../support/fake_meal_db.dart';
import '../support/prefs.dart';
import '../support/test_app.dart';

void main() {
  late FakeMealDb db;
  setUp(() => db = FakeMealDb());

  Future<void> pumpDetail(WidgetTester tester) async => tester.pumpWidget(
      testApp(const MealDetailScreen(mealId: '52772'),
          prefs: await mockPrefs(), db: db));

  testWidgets('shows spinner while loading', (tester) async {
    await pumpDetail(tester);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('shows title, tags, ingredients and numbered steps',
      (tester) async {
    await pumpDetail(tester);
    await tester.pumpAndSettle();
    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.text('Chicken'), findsOneWidget);
    expect(find.text('Japanese'), findsOneWidget);
    expect(find.text('3/4 cup soy sauce'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Bake for 20 minutes.'), 200);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('Watch on YouTube'), findsOneWidget);
  });

  testWidgets('hides YouTube button when no link', (tester) async {
    db.detailOverrides = {'strYoutube': ''};
    await pumpDetail(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Bake for 20 minutes.'), 200);
    expect(find.text('Watch on YouTube'), findsNothing);
  });

  testWidgets('error shows Retry, which shows loading then the meal',
      (tester) async {
    db.offline = true;
    await pumpDetail(tester);
    await tester.pumpAndSettle();
    expect(find.text("You're offline. Check your connection and try again."),
        findsOneWidget);

    db.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
  });

  testWidgets('heart on detail saves the meal', (tester) async {
    await pumpDetail(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pump();
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
  });

  testWidgets('back button sits on a tonal background over the photo',
      (tester) async {
    final prefs = await mockPrefs();
    await tester.pumpWidget(testApp(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => openMealDetail(context, '52772'),
          child: const Text('open'),
        ),
      ),
      prefs: prefs,
      db: db,
    ));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final back = find.byTooltip('Back');
    final backgrounds = find
        .descendant(
            of: find.ancestor(of: back, matching: find.byType(IconButton)),
            matching: find.byType(Material))
        .evaluate()
        .map((e) => (e.widget as Material).color);
    expect(backgrounds.any((c) => c != null && c.a > 0), true);
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
  });
}
