import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants.dart';
import '../domain/ingredient.dart';
import '../domain/recipe.dart';

/// Reads the ingredient and recipe catalog bundled in `assets/data/`.
class CatalogRepository {
  CatalogRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<Ingredient>> loadIngredients() async {
    final raw = await _bundle.loadString(ingredientsAssetPath);
    return (jsonDecode(raw) as List<dynamic>)
        .map((e) => Ingredient.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Recipe>> loadRecipes() async {
    final raw = await _bundle.loadString(recipesAssetPath);
    return (jsonDecode(raw) as List<dynamic>)
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => CatalogRepository(),
);

final ingredientsProvider = FutureProvider<List<Ingredient>>(
  (ref) => ref.watch(catalogRepositoryProvider).loadIngredients(),
);

final ingredientsByIdProvider = FutureProvider<Map<String, Ingredient>>((
  ref,
) async {
  final ingredients = await ref.watch(ingredientsProvider.future);
  return {for (final ingredient in ingredients) ingredient.id: ingredient};
});

final recipesProvider = FutureProvider<List<Recipe>>(
  (ref) => ref.watch(catalogRepositoryProvider).loadRecipes(),
);
