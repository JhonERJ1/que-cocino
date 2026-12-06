class RecipeIngredient {
  const RecipeIngredient({
    required this.ingredientId,
    required this.quantity,
    required this.unit,
    required this.optional,
  });

  final String ingredientId;
  final String quantity;
  final String unit;
  final bool optional;

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) =>
      RecipeIngredient(
        ingredientId: json['ingredientId'] as String,
        quantity: json['quantity'] as String,
        unit: json['unit'] as String,
        optional: json['optional'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
    'ingredientId': ingredientId,
    'quantity': quantity,
    'unit': unit,
    'optional': optional,
  };
}

class Recipe {
  const Recipe({
    required this.id,
    required this.title,
    required this.prepTimeMin,
    required this.servings,
    required this.difficulty,
    required this.vegetarian,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String title;
  final int prepTimeMin;
  final int servings;
  final String difficulty;
  final bool vegetarian;
  final List<RecipeIngredient> ingredients;
  final List<String> steps;

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
    id: json['id'] as String,
    title: json['title'] as String,
    prepTimeMin: json['prepTimeMin'] as int,
    servings: json['servings'] as int,
    difficulty: json['difficulty'] as String,
    vegetarian: json['vegetarian'] as bool? ?? false,
    ingredients: (json['ingredients'] as List<dynamic>)
        .map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
        .toList(),
    steps: (json['steps'] as List<dynamic>).cast<String>().toList(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'prepTimeMin': prepTimeMin,
    'servings': servings,
    'difficulty': difficulty,
    'vegetarian': vegetarian,
    'ingredients': ingredients.map((e) => e.toJson()).toList(),
    'steps': steps,
  };
}
