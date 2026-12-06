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
