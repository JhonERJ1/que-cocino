import 'package:flutter_test/flutter_test.dart';
import 'package:que_cocino/features/catalog/domain/ingredient.dart';
import 'package:que_cocino/features/catalog/domain/recipe.dart';
import 'package:que_cocino/features/recipes/domain/suggest_recipes.dart';

Ingredient _ingredient(String id, {bool animal = false}) => Ingredient(
  id: id,
  name: id,
  synonyms: const [],
  category: 'Despensa',
  isAnimalProduct: animal,
);

Recipe _recipe(
  String id,
  List<String> ingredientIds, {
  bool vegetarian = true,
  int prepTimeMin = 20,
}) => Recipe(
  id: id,
  title: id,
  prepTimeMin: prepTimeMin,
  servings: 2,
  difficulty: 'Fácil',
  vegetarian: vegetarian,
  ingredients: [
    for (final i in ingredientIds)
      RecipeIngredient(
        ingredientId: i,
        quantity: '1',
        unit: 'u',
        optional: false,
      ),
  ],
  steps: const ['Paso'],
);

final _catalog = {
  for (final i in [
    _ingredient('huevo'),
    _ingredient('papa'),
    _ingredient('cebolla'),
    _ingredient('arroz'),
    _ingredient('sal'),
    _ingredient('aceite'),
    _ingredient('pollo', animal: true),
  ])
    i.id: i,
};

void main() {
  test('CP-01: despensa {huevo, papa} y receta {huevo, papa, cebolla}', () {
    final result = suggestRecipes(
      recipes: [
        _recipe('tortilla', ['huevo', 'papa', 'cebolla']),
      ],
      ingredientsById: _catalog,
      pantryIds: {'huevo', 'papa'},
    );
    expect(result, hasLength(1));
    expect(result.first.percent, 67);
    expect(result.first.missing.map((i) => i.id), ['cebolla']);
  });

  test('CP-02: con todos los obligatorios es 100 % y va primero', () {
    final result = suggestRecipes(
      recipes: [
        _recipe('tortilla', ['huevo', 'papa', 'cebolla']),
        _recipe('papas', ['papa', 'huevo']),
      ],
      ingredientsById: _catalog,
      pantryIds: {'huevo', 'papa'},
    );
    expect(result.first.recipe.id, 'papas');
    expect(result.first.percent, 100);
    expect(result.first.missing, isEmpty);
  });

  test(
    'CP-03: la sal no cuenta como faltante aunque no esté en la despensa',
    () {
      final result = suggestRecipes(
        recipes: [
          _recipe('arroz-blanco', ['arroz', 'sal', 'aceite']),
        ],
        ingredientsById: _catalog,
        pantryIds: {'arroz'},
      );
      expect(result.first.percent, 100);
      expect(result.first.missing, isEmpty);
    },
  );

  test('despensa vacía devuelve lista vacía', () {
    final result = suggestRecipes(
      recipes: [
        _recipe('tortilla', ['huevo', 'papa', 'cebolla']),
        _recipe('arroz-blanco', ['arroz', 'sal']),
      ],
      ingredientsById: _catalog,
      pantryIds: {},
    );
    expect(result, isEmpty);
  });

  test('filtro vegetariano excluye recetas no vegetarianas', () {
    final result = suggestRecipes(
      recipes: [
        _recipe('pollo-con-papa', ['pollo', 'papa'], vegetarian: false),
        _recipe('tortilla', ['huevo', 'papa']),
      ],
      ingredientsById: _catalog,
      pantryIds: {'pollo', 'papa', 'huevo'},
      onlyVegetarian: true,
    );
    expect(result, isNotEmpty);
    expect(result.every((m) => m.recipe.vegetarian), isTrue);
  });
}
