import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'app_error.dart';
import 'meal_models.dart';

class MealApi {
  MealApi(this._client, {this.timeout = const Duration(seconds: 10)});

  final http.Client _client;
  final Duration timeout;

  Future<List<Category>> categories() async {
    final json = await _get('categories.php');
    final list = json['categories'] as List<dynamic>? ?? const [];
    return list.map((e) => Category.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<MealSummary>> byCategory(String category) =>
      _summaries('filter.php', {'c': category});

  Future<List<MealSummary>> search(String query) =>
      _summaries('search.php', {'s': query});

  Future<MealDetail> lookup(String id) => _detail('lookup.php', {'i': id});

  Future<MealDetail> random() => _detail('random.php');

  Future<List<MealSummary>> _summaries(
      String endpoint, Map<String, String> params) async {
    final meals = await _meals(endpoint, params);
    return meals.map(MealSummary.fromJson).toList();
  }

  Future<MealDetail> _detail(String endpoint,
      [Map<String, String>? params]) async {
    final meals = await _meals(endpoint, params);
    if (meals.isEmpty) throw const AppError(AppErrorKind.server);
    return MealDetail.fromJson(meals.first);
  }

  /// TheMealDB returns `{"meals": null}` for no results: that is an empty list.
  Future<List<Map<String, dynamic>>> _meals(
      String endpoint, Map<String, String>? params) async {
    final json = await _get(endpoint, params);
    final list = json['meals'] as List<dynamic>? ?? const [];
    return list.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> _get(String endpoint,
      [Map<String, String>? params]) async {
    final uri =
        Uri.https('www.themealdb.com', '/api/json/v1/1/$endpoint', params);
    try {
      final response = await _client.get(uri).timeout(timeout);
      if (response.statusCode != 200) {
        throw const AppError(AppErrorKind.server);
      }
      return jsonDecode(response.body) as Map<String, dynamic>;
    } on AppError {
      rethrow;
    } on TimeoutException {
      throw const AppError(AppErrorKind.timeout);
    } on SocketException {
      throw const AppError(AppErrorKind.noConnection);
    } on http.ClientException {
      throw const AppError(AppErrorKind.noConnection);
    } on Object {
      throw const AppError(AppErrorKind.server);
    }
  }
}
