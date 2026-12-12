import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mealmate/app.dart';

import 'support/prefs.dart';
import 'support/test_app.dart';

void main() {
  testWidgets('app boots on Home and switches to Favourites', (tester) async {
    await tester.pumpWidget(ProviderScope(
      retry: (_, _) => null,
      overrides: fakeDependencies(await mockPrefs()),
      child: const MealMateApp(),
    ));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(NavigationBar, 'Home'), findsOneWidget);
    expect(find.text('Beef Wellington'), findsOneWidget);

    await tester.tap(find.widgetWithText(NavigationBar, 'Favourites'));
    await tester.pumpAndSettle();
    expect(find.text('No favourites yet. Tap ♡ on a meal to save it here.'),
        findsOneWidget);
  });
}
