/// Ingredients that are always considered available (RF-11).
const Set<String> basicIngredientIds = {'sal', 'aceite', 'agua'};

/// A recipe is suggested when its match is at least this percent...
const int minMatchPercent = 50;

/// ...or when it is missing at most this many required ingredients.
const int maxMissingIngredients = 2;

/// Match percent from which the indicator is shown in green.
const int highMatchPercent = 80;

/// Minimum password length for registration (RF-01).
const int minPasswordLength = 8;

/// Minimum characters typed before the ingredient search suggests results.
const int minSearchLength = 2;

/// Catalog asset paths.
const String ingredientsAssetPath = 'assets/data/ingredients.json';
const String recipesAssetPath = 'assets/data/recipes.json';

/// Catalog categories, in the order they are shown in the pantry (RF-10).
const List<String> ingredientCategories = [
  'Verduras',
  'Frutas',
  'Carnes y pescados',
  'Lácteos y huevos',
  'Granos y pastas',
  'Despensa',
  'Condimentos',
];
