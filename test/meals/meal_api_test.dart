import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mealmate/meals/app_error.dart';
import 'package:mealmate/meals/meal_api.dart';

import '../support/fixtures.dart';

Matcher throwsAppError(AppErrorKind kind) =>
    throwsA(isA<AppError>().having((e) => e.kind, 'kind', kind));

void main() {
  test('search URL-encodes the query', () async {
    late Uri seen;
    final api = MealApi(MockClient((r) async {
      seen = r.url;
      return http.Response('{"meals":null}', 200);
    }));
    await api.search('mac & cheese');
    expect(seen.host, 'www.themealdb.com');
    expect(seen.path, '/api/json/v1/1/search.php');
    expect(seen.queryParameters['s'], 'mac & cheese');
  });

  test('meals:null returns empty list', () async {
    final api =
        MealApi(MockClient((_) async => http.Response('{"meals":null}', 200)));
    expect(await api.byCategory('Beef'), isEmpty);
  });

  test('byCategory parses partial summaries', () async {
    late Uri seen;
    final api = MealApi(MockClient((r) async {
      seen = r.url;
      return http.Response(
          jsonEncode({
            'meals': [summaryJson('1', 'Beef Wellington')]
          }),
          200);
    }));
    final meals = await api.byCategory('Beef');
    expect(seen.queryParameters['c'], 'Beef');
    expect(meals.single.name, 'Beef Wellington');
  });

  test('categories parses names', () async {
    final api = MealApi(MockClient((_) async => http.Response(
        jsonEncode({
          'categories': [
            {'strCategory': 'Beef', 'strCategoryThumb': 't'}
          ]
        }),
        200)));
    expect((await api.categories()).map((c) => c.name), ['Beef']);
  });

  test('lookup parses full meal', () async {
    late Uri seen;
    final api = MealApi(MockClient((r) async {
      seen = r.url;
      return http.Response(jsonEncode({'meals': [mealJson()]}), 200);
    }));
    final meal = await api.lookup('52772');
    expect(seen.queryParameters['i'], '52772');
    expect(meal.summary.name, 'Teriyaki Chicken Casserole');
  });

  test('lookup with no meal is a server error', () async {
    final api =
        MealApi(MockClient((_) async => http.Response('{"meals":null}', 200)));
    expect(api.lookup('0'), throwsAppError(AppErrorKind.server));
  });

  test('socket failure becomes noConnection', () async {
    final api =
        MealApi(MockClient((_) async => throw const SocketException('down')));
    expect(api.categories(), throwsAppError(AppErrorKind.noConnection));
  });

  test('client exception becomes noConnection', () async {
    final api =
        MealApi(MockClient((_) async => throw http.ClientException('down')));
    expect(api.search('a'), throwsAppError(AppErrorKind.noConnection));
  });

  test('slow response becomes timeout', () async {
    final api = MealApi(
      MockClient((_) => Completer<http.Response>().future),
      timeout: const Duration(milliseconds: 10),
    );
    expect(api.random(), throwsAppError(AppErrorKind.timeout));
  });

  test('500 and bad JSON become server', () async {
    for (final res in [http.Response('', 500), http.Response('<html>', 200)]) {
      final api = MealApi(MockClient((_) async => res));
      await expectLater(api.categories(), throwsAppError(AppErrorKind.server));
    }
  });

  test('error messages are friendly', () {
    expect(const AppError(AppErrorKind.noConnection).message,
        "You're offline. Check your connection and try again.");
    expect(const AppError(AppErrorKind.timeout).message,
        'MealMate is taking too long to respond. Try again.');
    expect(const AppError(AppErrorKind.server).message,
        'Something went wrong loading meals. Try again.');
  });
}
