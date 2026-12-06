class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.synonyms,
    required this.category,
    required this.isAnimalProduct,
  });

  final String id;
  final String name;
  final List<String> synonyms;
  final String category;
  final bool isAnimalProduct;

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
    id: json['id'] as String,
    name: json['name'] as String,
    synonyms: (json['synonyms'] as List<dynamic>? ?? const [])
        .cast<String>()
        .toList(),
    category: json['category'] as String,
    isAnimalProduct: json['isAnimalProduct'] as bool? ?? false,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'synonyms': synonyms,
    'category': category,
    'isAnimalProduct': isAnimalProduct,
  };
}

const _accents = {
  'á': 'a',
  'é': 'e',
  'í': 'i',
  'ó': 'o',
  'ú': 'u',
  'ü': 'u',
  'ñ': 'n',
};

/// Lowercases [text] and removes Spanish accents, for searching.
String normalizeText(String text) {
  final lower = text.toLowerCase().trim();
  final buffer = StringBuffer();
  for (final char in lower.split('')) {
    buffer.write(_accents[char] ?? char);
  }
  return buffer.toString();
}

extension IngredientSearch on Ingredient {
  /// Whether [query] appears in the name or a synonym, ignoring accents/case.
  bool matchesQuery(String query) {
    final needle = normalizeText(query);
    if (needle.isEmpty) return false;
    return [name, ...synonyms].any((t) => normalizeText(t).contains(needle));
  }
}
