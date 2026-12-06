import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/router.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/logout_button.dart';
import '../../../core/widgets/recipe_avatar.dart';
import '../data/favorites_repository.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
        actions: const [LogoutButton()],
      ),
      body: favorites.when(
        loading: () => const LoadingView(),
        error: (_, _) =>
            const ErrorView(message: 'No se pudieron cargar tus favoritos'),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.favorite_border,
              message:
                  'Aún no tienes favoritos.\n'
                  'Toca el corazón en una receta para guardarla.',
            );
          }
          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, _) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final favorite = items[index];
              return ListTile(
                leading: RecipeAvatar(title: favorite.title),
                title: Text(favorite.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push(AppRoutes.recipe(favorite.recipeId)),
              );
            },
          );
        },
      ),
    );
  }
}
