import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../catalog/data/catalog_repository.dart';
import '../../catalog/domain/recipe.dart';
import '../../favorites/presentation/favorite_button.dart';
import '../../pantry/data/pantry_repository.dart';
import 'recipes_providers.dart';

class RecipeDetailScreen extends ConsumerWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipe = ref.watch(recipeByIdProvider(recipeId));
    return recipe.when(
      loading: () => Scaffold(appBar: AppBar(), body: const LoadingView()),
      error: (_, _) => Scaffold(
        appBar: AppBar(),
        body: const ErrorView(message: 'No se pudo cargar la receta'),
      ),
      data: (recipe) => recipe == null
          ? Scaffold(
              appBar: AppBar(),
              body: const ErrorView(message: 'Receta no encontrada'),
            )
          : _RecipeDetail(recipe: recipe),
    );
  }
}

class _RecipeDetail extends ConsumerWidget {
  const _RecipeDetail({required this.recipe});

  final Recipe recipe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final available = {...ref.watch(pantryIdsProvider), ...basicIngredientIds};
    final ingredientsById = ref.watch(ingredientsByIdProvider).value ?? {};
    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [FavoriteButton(recipe: recipe)],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.timer_outlined),
                label: Text('${recipe.prepTimeMin} min'),
              ),
              Chip(
                avatar: const Icon(Icons.people_outline),
                label: Text('${recipe.servings} porciones'),
              ),
              Chip(
                avatar: const Icon(Icons.signal_cellular_alt),
                label: Text(recipe.difficulty),
              ),
              if (recipe.vegetarian)
                const Chip(
                  avatar: Icon(Icons.eco_outlined),
                  label: Text('Vegetariana'),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Ingredientes', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final item in recipe.ingredients)
            _IngredientRow(
              name:
                  ingredientsById[item.ingredientId]?.name ?? item.ingredientId,
              amount: '${item.quantity} ${item.unit}',
              optional: item.optional,
              available: available.contains(item.ingredientId),
            ),
          const SizedBox(height: 24),
          Text('Preparación', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (var i = 0; i < recipe.steps.length; i++)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(radius: 14, child: Text('${i + 1}')),
              title: Text(recipe.steps[i]),
            ),
        ],
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  const _IngredientRow({
    required this.name,
    required this.amount,
    required this.optional,
    required this.available,
  });

  final String name;
  final String amount;
  final bool optional;
  final bool available;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: Icon(
        available ? Icons.check_circle : Icons.radio_button_unchecked,
        color: available ? Colors.green : colors.outline,
      ),
      title: Text(optional ? '$name (opcional)' : name),
      trailing: Text(amount),
    );
  }
}
