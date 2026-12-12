import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'fixtures.dart';

/// A fake TheMealDB backend. Records each request as `endpoint?query`.
class FakeMealDb {
  final requests = <String>[];

  /// While true, every request fails as if the device were offline.
  bool offline = false;

  /// When set, responses wait until it completes, like a slow network.
  Completer<void>? gate;

  Map<String, List<Map<String, dynamic>>> categoryMeals = {
    'Beef': [summaryJson('1', 'Beef Wellington')],
    'Chicken': [summaryJson('2', 'Chicken Curry')],
  };

  /// Fields replaced in every lookup/random meal.
  Map<String, dynamic> detailOverrides = {};

  Map<String, List<Map<String, dynamic>>> searchResults = {
    'pie': [summaryJson('3', 'Apple Pie')],
  };

  late final http.Client client = MockClient((request) async {
    final endpoint = request.url.pathSegments.last;
    final query = request.url.query;
    requests.add(query.isEmpty ? endpoint : '$endpoint?$query');
    await gate?.future;
    if (offline) throw const SocketException('offline');
    final params = request.url.queryParameters;
    final body = switch (endpoint) {
      'categories.php' => {
          'categories': [
            for (final name in categoryMeals.keys)
              {'strCategory': name, 'strCategoryThumb': 'https://img/$name.png'}
          ]
        },
      'filter.php' => {'meals': categoryMeals[params['c']]},
      'search.php' => {'meals': searchResults[params['s']]},
      'lookup.php' || 'random.php' => {
          'meals': [mealJson(overrides: detailOverrides)]
        },
      _ => throw StateError('unexpected $endpoint'),
    };
    return http.Response(jsonEncode(body), 200,
        headers: {'content-type': 'application/json; charset=utf-8'});
  });
}
