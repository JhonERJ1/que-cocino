import 'package:flutter_test/flutter_test.dart';
import 'package:que_cocino/core/constants.dart';
import 'package:que_cocino/features/catalog/domain/ingredient.dart';
import 'package:que_cocino/features/pantry/domain/pantry_item.dart';

PantryItem _item(String id, String category) => PantryItem(
  ingredientId: id,
  name: id,
  category: category,
  addedAt: DateTime(2026),
);

void main() {
  final pantry = [
    _item('huevo', 'Lácteos y huevos'),
    _item('papa', 'Verduras'),
  ];

  test('detecta un ingrediente que ya está en la despensa', () {
    expect(containsIngredient(pantry, 'huevo'), isTrue);
    expect(containsIngredient(pantry, 'cebolla'), isFalse);
  });

  test('agrupa la despensa por categoría en el orden del catálogo', () {
    final groups = groupByCategory(pantry, ingredientCategories);
    expect(groups.keys, ['Verduras', 'Lácteos y huevos']);
  });

  test('la búsqueda ignora tildes, mayúsculas y usa sinónimos', () {
    const brocoli = Ingredient(
      id: 'brocoli',
      name: 'Brócoli',
      synonyms: [],
      category: 'Verduras',
      isAnimalProduct: false,
    );
    const guineo = Ingredient(
      id: 'guineo',
      name: 'Guineo',
      synonyms: ['banana'],
      category: 'Frutas',
      isAnimalProduct: false,
    );
    expect(brocoli.matchesQuery('BROCO'), isTrue);
    expect(guineo.matchesQuery('banana'), isTrue);
    expect(guineo.matchesQuery('papa'), isFalse);
  });
}
