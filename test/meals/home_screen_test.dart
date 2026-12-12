import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/meals/home_screen.dart';
import 'package:mealmate/meals/meal_detail_screen.dart';
import 'package:mealmate/shared/meal_card.dart';

import '../support/fake_meal_db.dart';
import '../support/prefs.dart';
import '../support/test_app.dart';

void main() {
  late FakeMealDb db;
  setUp(() => db = FakeMealDb());

  Future<void> pumpHome(WidgetTester tester) async {
    await tester.pumpWidget(
        testApp(const HomeScreen(), prefs: await mockPrefs(), db: db));
    await tester.pumpAndSettle();
  }

  testWidgets('loads first category grid', (tester) async {
    await pumpHome(tester);
    expect(find.widgetWithText(ChoiceChip, 'Beef'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Chicken'), findsOneWidget);
    expect(find.text('Beef Wellington'), findsOneWidget);
  });

  testWidgets('tapping a category chip shows its meals', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chicken'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Curry'), findsOneWidget);
    expect(find.text('Beef Wellington'), findsNothing);
  });

  testWidgets('typing searches only after the 400 ms debounce',
      (tester) async {
    await pumpHome(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump(const Duration(milliseconds: 399));
    expect(db.requests.where((r) => r.startsWith('search.php')), isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(db.requests.last, 'search.php?s=zzz');
    expect(find.text("No meals found for 'zzz'"), findsOneWidget);
  });

  testWidgets('clear button returns to the category', (tester) async {
    await pumpHome(tester);
    await tester.enterText(find.byType(TextField), 'pie');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(find.text('Apple Pie'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Beef Wellington'), findsOneWidget);
  });

  testWidgets('offline shows error, then Retry recovers', (tester) async {
    db.offline = true;
    await pumpHome(tester);
    expect(find.text("You're offline. Check your connection and try again."),
        findsOneWidget);
    db.offline = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Beef Wellington'), findsOneWidget);
  });

  testWidgets('tapping a card opens the recipe', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.byType(MealCard));
    await tester.pumpAndSettle();
    expect(find.byType(MealDetailScreen), findsOneWidget);
    expect(db.requests.last, 'lookup.php?i=1');
  });

  testWidgets('Surprise me opens a random recipe', (tester) async {
    await pumpHome(tester);
    await tester.tap(find.byTooltip('Surprise me'));
    await tester.pumpAndSettle();
    expect(db.requests, contains('random.php'));
    expect(find.text('Teriyaki Chicken Casserole'), findsOneWidget);
    expect(find.byType(MealDetailScreen), findsOneWidget);
  });

  testWidgets('Surprise me offline shows a snackbar', (tester) async {
    await pumpHome(tester);
    db.offline = true;
    await tester.tap(find.byTooltip('Surprise me'));
    await tester.pump();
    await tester.pump();
    expect(
        find.descendant(
            of: find.byType(SnackBar),
            matching: find
                .text("You're offline. Check your connection and try again.")),
        findsOneWidget);
    expect(find.byType(MealDetailScreen), findsNothing);
  });

  testWidgets('switching category shows loading, not the old meals',
      (tester) async {
    await pumpHome(tester);
    db.gate = Completer();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chicken'));
    await tester.pump();
    expect(find.text('Beef Wellington'), findsNothing);
    expect(find.byKey(const ValueKey('skeleton-card')), findsWidgets);
    db.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Chicken Curry'), findsOneWidget);
  });

  testWidgets('a new search never shows the previous empty result',
      (tester) async {
    await pumpHome(tester);
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    db.gate = Completer();
    await tester.enterText(find.byType(TextField), 'pie');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
    expect(find.textContaining('No meals found'), findsNothing);
    db.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Apple Pie'), findsOneWidget);
  });

  testWidgets('tapping a category during a search clears the search',
      (tester) async {
    await pumpHome(tester);
    await tester.enterText(find.byType(TextField), 'pie');
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Chicken'));
    await tester.pumpAndSettle();
    expect(find.text('Chicken Curry'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty);
  });
}
