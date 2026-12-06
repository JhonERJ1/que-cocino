import 'package:flutter_test/flutter_test.dart';
import 'package:que_cocino/core/constants.dart';
import 'package:que_cocino/features/catalog/data/catalog_repository.dart';
import 'package:que_cocino/features/catalog/domain/ingredient.dart';
import 'package:que_cocino/features/catalog/domain/recipe.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<Ingredient> ingredients;
  late List<Recipe> recipes;
  late Map<String, Ingredient> ingredientsById;

  setUpAll(() async {
    final repository = CatalogRepository();
    ingredients = await repository.loadIngredients();
    recipes = await repository.loadRecipes();
    ingredientsById = {for (final i in ingredients) i.id: i};
  });

  test('todo ingredientId de las recetas existe en el catálogo', () {
    for (final recipe in recipes) {
      for (final item in recipe.ingredients) {
        expect(
          ingredientsById.containsKey(item.ingredientId),
          isTrue,
          reason: '${recipe.id} usa ${item.ingredientId}',
        );
      }
    }
  });

  test('existen los ingredientes básicos sal, aceite y agua', () {
    for (final id in basicIngredientIds) {
      expect(ingredientsById.containsKey(id), isTrue, reason: id);
    }
  });

  test('los ids son únicos en ambos archivos', () {
    expect(ingredientsById.length, ingredients.length);
    expect(recipes.map((r) => r.id).toSet().length, recipes.length);
  });

  test('las recetas vegetarianas no usan productos animales', () {
    for (final recipe in recipes.where((r) => r.vegetarian)) {
      for (final item in recipe.ingredients) {
        expect(
          ingredientsById[item.ingredientId]!.isAnimalProduct,
          isFalse,
          reason: '${recipe.id} usa ${item.ingredientId}',
        );
      }
    }
  });
}
