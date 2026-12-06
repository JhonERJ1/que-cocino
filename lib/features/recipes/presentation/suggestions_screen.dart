import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/logout_button.dart';
import '../domain/recipe_match.dart';
import 'recipes_providers.dart';
import 'widgets/recipe_match_card.dart';

class SuggestionsScreen extends ConsumerWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final suggestions = ref.watch(suggestionsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('¿Qué cocino?'),
        actions: const [LogoutButton()],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Solo vegetarianas'),
            secondary: const Icon(Icons.eco_outlined),
            value: ref.watch(onlyVegetarianProvider),
            onChanged: ref.read(onlyVegetarianProvider.notifier).set,
          ),
          Expanded(child: _buildResults(context, suggestions)),
        ],
      ),
    );
  }

  Widget _buildResults(
    BuildContext context,
    AsyncValue<List<RecipeMatch>> suggestions,
  ) {
    return suggestions.when(
      loading: () => const LoadingView(),
      error: (_, _) =>
          const ErrorView(message: 'No se pudieron cargar las recetas'),
      data: (matches) {
        if (matches.isEmpty) {
          return EmptyState(
            icon: Icons.restaurant_menu,
            message:
                'Aún no hay recetas para tu despensa.\n'
                'Agrega más ingredientes.',
            actionLabel: 'Ir a Despensa',
            onAction: () => context.go(AppRoutes.pantry),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 16),
          itemCount: matches.length,
          itemBuilder: (context, index) {
            final match = matches[index];
            return RecipeMatchCard(
              match: match,
              onTap: () => context.push(AppRoutes.recipe(match.recipe.id)),
            );
          },
        );
      },
    );
  }
}
