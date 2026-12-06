class PantryItem {
  const PantryItem({
    required this.ingredientId,
    required this.name,
    required this.category,
    required this.addedAt,
  });

  final String ingredientId;
  final String name;
  final String category;
  final DateTime addedAt;

  /// [json] must carry `addedAt` as a [DateTime].
  factory PantryItem.fromJson(Map<String, dynamic> json) => PantryItem(
    ingredientId: json['ingredientId'] as String,
    name: json['name'] as String,
    category: json['category'] as String,
    addedAt: json['addedAt'] as DateTime? ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'ingredientId': ingredientId,
    'name': name,
    'category': category,
    'addedAt': addedAt,
  };
}

/// Whether [ingredientId] is already in the pantry (no duplicates, RF-06).
bool containsIngredient(Iterable<PantryItem> items, String ingredientId) =>
    items.any((item) => item.ingredientId == ingredientId);

/// Groups the pantry by category following [categoryOrder] (RF-10).
Map<String, List<PantryItem>> groupByCategory(
  Iterable<PantryItem> items,
  List<String> categoryOrder,
) {
  final groups = <String, List<PantryItem>>{};
  for (final item in items) {
    groups.putIfAbsent(item.category, () => []).add(item);
  }
  for (final list in groups.values) {
    list.sort((a, b) => a.name.compareTo(b.name));
  }
  int rank(String category) {
    final index = categoryOrder.indexOf(category);
    return index == -1 ? categoryOrder.length : index;
  }

  final keys = groups.keys.toList()..sort((a, b) => rank(a) - rank(b));
  return {for (final key in keys) key: groups[key]!};
}
