import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/recipe.dart';
import '../../pantry/data/pantry_repository.dart';
import '../domain/recipe_match.dart';
import '../domain/suggest_recipes.dart';

/// "Solo vegetarianas" switch (RF-15).
class OnlyVegetarianNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final onlyVegetarianProvider = NotifierProvider<OnlyVegetarianNotifier, bool>(
  OnlyVegetarianNotifier.new,
);

final suggestionsProvider = FutureProvider<List<RecipeMatch>>((ref) async {
  final recipes = await ref.watch(recipesProvider.future);
  final ingredientsById = await ref.watch(ingredientsByIdProvider.future);
  final pantry = await ref.watch(pantryItemsProvider.future);
  return suggestRecipes(
    recipes: recipes,
    ingredientsById: ingredientsById,
    pantryIds: pantry.map((item) => item.ingredientId).toSet(),
    onlyVegetarian: ref.watch(onlyVegetarianProvider),
  );
});

/// Recipe by id, or null when it does not exist in the catalog.
final recipeByIdProvider = FutureProvider.family<Recipe?, String>((
  ref,
  id,
) async {
  final recipes = await ref.watch(recipesProvider.future);
  for (final recipe in recipes) {
    if (recipe.id == id) return recipe;
  }
  return null;
});
