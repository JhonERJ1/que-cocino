import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../catalog/domain/ingredient.dart';

/// Bottom sheet that lets the user pick an ingredient from the catalog.
/// Returns the selected [Ingredient] when closed.
class AddIngredientSheet extends StatelessWidget {
  const AddIngredientSheet({super.key, required this.ingredients});

  final List<Ingredient> ingredients;

  static Future<Ingredient?> show(
    BuildContext context,
    List<Ingredient> ingredients,
  ) => showModalBottomSheet<Ingredient>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => AddIngredientSheet(ingredients: ingredients),
  );

  Iterable<Ingredient> _options(TextEditingValue value) {
    if (value.text.trim().length < minSearchLength) return const [];
    return ingredients.where((i) => i.matchesQuery(value.text)).take(8);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.6,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Agregar ingrediente',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Autocomplete<Ingredient>(
              displayStringForOption: (ingredient) => ingredient.name,
              optionsBuilder: _options,
              onSelected: (ingredient) => Navigator.pop(context, ingredient),
              fieldViewBuilder: (context, controller, focusNode, onSubmit) =>
                  TextField(
                    controller: controller,
                    focusNode: focusNode,
                    autofocus: true,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => onSubmit(),
                    decoration: const InputDecoration(
                      hintText: 'Busca un ingrediente (ej. cebolla)',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(),
                    ),
                  ),
              optionsViewBuilder: (context, onSelected, options) => Align(
                alignment: Alignment.topLeft,
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 280),
                    child: ListView(
                      padding: EdgeInsets.zero,
                      shrinkWrap: true,
                      children: [
                        for (final ingredient in options)
                          ListTile(
                            title: Text(ingredient.name),
                            subtitle: Text(ingredient.category),
                            onTap: () => onSelected(ingredient),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Escribe al menos $minSearchLength letras. '
              'Sal, aceite y agua siempre cuentan como disponibles.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
