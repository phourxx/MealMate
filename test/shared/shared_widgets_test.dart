import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/favourites/favourites_store.dart';
import 'package:mealmate/meals/app_error.dart';
import 'package:mealmate/meals/meal_models.dart';
import 'package:mealmate/shared/meal_card.dart';
import 'package:mealmate/shared/meal_grid.dart';
import 'package:mealmate/shared/state_views.dart';

import '../support/prefs.dart';
import '../support/test_app.dart';

const meal = MealSummary(id: '1', name: 'Apple Pie', thumbUrl: 'https://img/1.jpg');

void main() {
  testWidgets('ErrorView shows friendly text and Retry calls back',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(testApp(
      ErrorView(
          error: const AppError(AppErrorKind.noConnection),
          onRetry: () => tapped = true),
      prefs: await mockPrefs(),
    ));
    expect(find.text("You're offline. Check your connection and try again."),
        findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(tapped, true);
  });

  testWidgets('ErrorView hides raw exception text', (tester) async {
    await tester.pumpWidget(testApp(
      ErrorView(error: Exception('boom'), onRetry: () {}),
      prefs: await mockPrefs(),
    ));
    expect(find.textContaining('boom'), findsNothing);
    expect(find.text('Something went wrong loading meals. Try again.'),
        findsOneWidget);
  });

  testWidgets('EmptyView shows its message', (tester) async {
    await tester.pumpWidget(testApp(
      const EmptyView(message: 'Nothing here'),
      prefs: await mockPrefs(),
    ));
    expect(find.text('Nothing here'), findsOneWidget);
  });

  testWidgets('MealCard heart toggles favourite', (tester) async {
    await tester.pumpWidget(testApp(
      Scaffold(body: MealCard(meal: meal, onTap: () {})),
      prefs: await mockPrefs(),
    ));
    await tester.tap(find.byTooltip('Add to favourites'));
    await tester.pump();
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MealCard)));
    expect(container.read(favouritesProvider).map((m) => m.id), ['1']);
    expect(find.byTooltip('Remove from favourites'), findsOneWidget);
  });

  testWidgets('MealGrid shows names and reports taps', (tester) async {
    MealSummary? tapped;
    await tester.pumpWidget(testApp(
      Scaffold(body: MealGrid(meals: const [meal], onTap: (m) => tapped = m)),
      prefs: await mockPrefs(),
    ));
    await tester.tap(find.text('Apple Pie'));
    expect(tapped?.id, '1');
  });

  testWidgets('LoadingGrid shows skeleton placeholders', (tester) async {
    await tester.pumpWidget(testApp(
      const Scaffold(body: LoadingGrid()),
      prefs: await mockPrefs(),
    ));
    expect(find.byKey(const ValueKey('skeleton-card')), findsWidgets);
  });
}
