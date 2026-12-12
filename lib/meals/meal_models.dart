String? _clean(Object? value) {
  if (value is! String) return null;
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

const _youtubeHosts = {
  'youtube.com',
  'www.youtube.com',
  'm.youtube.com',
  'youtu.be',
};

/// The link only if it is an https YouTube URL, so the app never opens other
/// schemes or sites from API data.
String? _youtubeUrl(Object? value) {
  final url = _clean(value);
  final uri = url == null ? null : Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return null;
  return _youtubeHosts.contains(uri.host) ? url : null;
}

class Category {
  const Category({required this.name, required this.thumbUrl});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    name: _clean(json['strCategory']) ?? '',
    thumbUrl: _clean(json['strCategoryThumb']) ?? '',
  );

  final String name;
  final String thumbUrl;
}

class MealSummary {
  const MealSummary({
    required this.id,
    required this.name,
    required this.thumbUrl,
    this.category,
    this.area,
  });

  /// Accepts both TheMealDB's shape and this class's own [toJson] shape.
  factory MealSummary.fromJson(Map<String, dynamic> json) => MealSummary(
    id: _clean(json['idMeal'] ?? json['id']) ?? '',
    name: _clean(json['strMeal'] ?? json['name']) ?? '',
    thumbUrl: _clean(json['strMealThumb'] ?? json['thumbUrl']) ?? '',
    category: _clean(json['strCategory'] ?? json['category']),
    area: _clean(json['strArea'] ?? json['area']),
  );

  final String id;
  final String name;
  final String thumbUrl;
  final String? category;
  final String? area;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'thumbUrl': thumbUrl,
    'category': category,
    'area': area,
  };

  @override
  bool operator ==(Object other) => other is MealSummary && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Ingredient {
  const Ingredient({required this.name, required this.measure});

  final String name;
  final String measure;
}

class MealDetail {
  const MealDetail({
    required this.summary,
    required this.ingredients,
    required this.steps,
    this.youtubeUrl,
    this.tags = const [],
  });

  factory MealDetail.fromJson(Map<String, dynamic> json) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = _clean(json['strIngredient$i']);
      if (name == null) continue;
      ingredients.add(
        Ingredient(name: name, measure: _clean(json['strMeasure$i']) ?? ''),
      );
    }

    final steps = (_clean(json['strInstructions']) ?? '')
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim().replaceFirst(_stepPrefix, '').trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final tags = (_clean(json['strTags']) ?? '')
        .split(',')
        .map((t) => t.trim())
        .where((t) => t.isNotEmpty)
        .toList();

    return MealDetail(
      summary: MealSummary.fromJson(json),
      ingredients: ingredients,
      steps: steps,
      youtubeUrl: _youtubeUrl(json['strYoutube']),
      tags: tags,
    );
  }

  static final _stepPrefix = RegExp(
    r'^(step\s*\d+[:.)]?|\d+[.)])\s*',
    caseSensitive: false,
  );

  final MealSummary summary;
  final List<Ingredient> ingredients;
  final List<String> steps;
  final String? youtubeUrl;
  final List<String> tags;
}
