import 'package:flutter_test/flutter_test.dart';
import 'package:recipe_finder/main.dart';
import 'package:recipe_finder/models/recipe.dart';

void main() {
  testWidgets('shows the home screen', (tester) async {
    await tester.pumpWidget(const RecipeFinderApp());
    expect(find.text('Generate recipes'), findsOneWidget);
  });

  test('parses an AI recipe response', () {
    final res = RecipeResponse.fromJson({
      'assistant_note': 'Assumed 2 servings.',
      'recipes': [
        {
          'title': 'Avocado Toast',
          'cuisine': 'American',
          'description': 'Simple and fresh.',
          'difficulty': 'easy',
          'prep_minutes': 5,
          'cook_minutes': 2,
          'total_minutes': 7,
          'servings': 1,
          'ingredients': [
            {
              'name': 'Bread',
              'quantity': '2 slices',
              'substitutes': ['Sourdough'],
              'optional': false,
            }
          ],
          'steps': ['Toast the bread.', 'Top with mashed avocado.'],
          'nutrition_per_serving': {
            'calories': 320,
            'protein_g': 9.5,
            'carbs_g': 30,
            'fat_g': 18,
            'fiber_g': 8,
          },
          'dietary_tags': ['vegan'],
          'missing_ingredients': [],
          'tips': ['Add lemon juice.'],
        }
      ],
    });

    expect(res.note, 'Assumed 2 servings.');
    expect(res.recipes.single.title, 'Avocado Toast');
    expect(res.recipes.single.nutrition.proteinG, 9.5);
    expect(res.recipes.single.ingredients.single.substitutes, ['Sourdough']);
    expect(res.recipes.single.totalMinutes, 7);
  });

  test('request serialises correctly', () {
    final json = const RecipeRequest(
      query: 'dal',
      ingredients: ['red lentils'],
      diets: ['vegan'],
      maxMinutes: 30,
    ).toJson();
    expect(json['ingredients'], ['red lentils']);
    expect(json['maxMinutes'], 30);
    expect(json['cuisine'], '');
  });
}
