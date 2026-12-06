import '../../catalog/domain/ingredient.dart';
import '../../catalog/domain/recipe.dart';

class RecipeMatch {
  const RecipeMatch({
    required this.recipe,
    required this.percent,
    required this.missing,
  });

  final Recipe recipe;
  final int percent;
  final List<Ingredient> missing;
}
