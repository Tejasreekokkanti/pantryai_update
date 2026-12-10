double _num(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? ''}') ?? 0;
}

int _int(dynamic v) => _num(v).round();
String _str(dynamic v) => v == null ? '' : '$v';
List<String> _strList(dynamic v) =>
    v is List ? v.map((e) => '$e').toList() : <String>[];

class Nutrition {
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  const Nutrition({
    this.calories = 0,
    this.proteinG = 0,
    this.carbsG = 0,
    this.fatG = 0,
    this.fiberG = 0,
  });

  factory Nutrition.fromJson(Map<String, dynamic> j) => Nutrition(
        calories: _num(j['calories']),
        proteinG: _num(j['protein_g']),
        carbsG: _num(j['carbs_g']),
        fatG: _num(j['fat_g']),
        fiberG: _num(j['fiber_g']),
      );
}

class RecipeIngredient {
  final String name;
  final String quantity;
  final List<String> substitutes;
  final bool optional;

  const RecipeIngredient({
    required this.name,
    required this.quantity,
    this.substitutes = const [],
    this.optional = false,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> j) => RecipeIngredient(
        name: _str(j['name']),
        quantity: _str(j['quantity']),
        substitutes: _strList(j['substitutes']),
        optional: j['optional'] == true,
      );
}

class Recipe {
  final String title;
  final String cuisine;
  final String description;
  final String difficulty;
  final int prepMinutes;
  final int cookMinutes;
  final int totalMinutes;
  final int servings;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;
  final Nutrition nutrition;
  final List<String> dietaryTags;
  final List<String> missingIngredients;
  final List<String> tips;

  const Recipe({
    required this.title,
    required this.cuisine,
    required this.description,
    required this.difficulty,
    required this.prepMinutes,
    required this.cookMinutes,
    required this.totalMinutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    required this.nutrition,
    required this.dietaryTags,
    required this.missingIngredients,
    required this.tips,
  });

  factory Recipe.fromJson(Map<String, dynamic> j) {
    final prep = _int(j['prep_minutes']);
    final cook = _int(j['cook_minutes']);
    final total = _int(j['total_minutes']);
    final nutritionMap =
        (j['nutrition_per_serving'] as Map?)?.cast<String, dynamic>() ?? {};

    return Recipe(
      title: _str(j['title']),
      cuisine: _str(j['cuisine']),
      description: _str(j['description']),
      difficulty: _str(j['difficulty']),
      prepMinutes: prep,
      cookMinutes: cook,
      totalMinutes: total > 0 ? total : prep + cook,
      servings: _int(j['servings']) > 0 ? _int(j['servings']) : 1,
      ingredients: (j['ingredients'] as List? ?? [])
          .whereType<Map>()
          .map((e) => RecipeIngredient.fromJson(e.cast<String, dynamic>()))
          .toList(),
      steps: _strList(j['steps']),
      nutrition: Nutrition.fromJson(nutritionMap),
      dietaryTags: _strList(j['dietary_tags']),
      missingIngredients: _strList(j['missing_ingredients']),
      tips: _strList(j['tips']),
    );
  }
}

class RecipeResponse {
  final List<Recipe> recipes;
  final String note;

  const RecipeResponse({required this.recipes, required this.note});

  factory RecipeResponse.fromJson(Map<String, dynamic> j) => RecipeResponse(
        recipes: (j['recipes'] as List? ?? [])
            .whereType<Map>()
            .map((e) => Recipe.fromJson(e.cast<String, dynamic>()))
            .toList(),
        note: _str(j['assistant_note']),
      );
}

/// What the user asks the AI for.
class RecipeRequest {
  final String query;
  final List<String> ingredients;
  final String? cuisine;
  final List<String> diets;
  final int? maxMinutes;
  final int servings;
  final int count;
  final List<String> exclude;

  const RecipeRequest({
    this.query = '',
    this.ingredients = const [],
    this.cuisine,
    this.diets = const [],
    this.maxMinutes,
    this.servings = 2,
    this.count = 3,
    this.exclude = const [],
  });

  Map<String, dynamic> toJson() => {
        'query': query,
        'ingredients': ingredients,
        'cuisine': cuisine ?? '',
        'diets': diets,
        'maxMinutes': maxMinutes,
        'servings': servings,
        'count': count,
        'exclude': exclude,
      };
}
