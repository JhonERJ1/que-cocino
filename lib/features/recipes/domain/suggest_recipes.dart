import '../../../core/constants.dart';
import '../../catalog/domain/ingredient.dart';
import '../../catalog/domain/recipe.dart';
import 'recipe_match.dart';

/// Returns the recipes that can be cooked with [pantryIds], best match first.
List<RecipeMatch> suggestRecipes({
  required List<Recipe> recipes,
  required Map<String, Ingredient> ingredientsById,
  required Set<String> pantryIds,
  bool onlyVegetarian = false,
}) {
  final available = {...pantryIds, ...basicIngredientIds};
  final matches = <RecipeMatch>[];

  for (final recipe in recipes) {
    if (onlyVegetarian && !recipe.vegetarian) continue;

    final required = recipe.ingredients
        .where(
          (i) => !i.optional && !basicIngredientIds.contains(i.ingredientId),
        )
        .map((i) => i.ingredientId)
        .toSet();
    if (required.isEmpty) continue;

    final have = required.intersection(available);
    final missing = required.difference(available);
    if (have.isEmpty) continue;

    final percent = (have.length / required.length * 100).round();
    if (percent < minMatchPercent && missing.length > maxMissingIngredients) {
      continue;
    }

    matches.add(
      RecipeMatch(
        recipe: recipe,
        percent: percent,
        missing: [
          for (final id in missing)
            if (ingredientsById[id] != null) ingredientsById[id]!,
        ],
      ),
    );
  }

  matches.sort((a, b) {
    final byPercent = b.percent.compareTo(a.percent);
    if (byPercent != 0) return byPercent;
    final byMissing = a.missing.length.compareTo(b.missing.length);
    if (byMissing != 0) return byMissing;
    return a.recipe.prepTimeMin.compareTo(b.recipe.prepTimeMin);
  });
  return matches;
}
