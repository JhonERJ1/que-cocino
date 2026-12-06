import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../auth/data/auth_repository.dart';
import '../../catalog/domain/recipe.dart';
import '../data/favorites_repository.dart';

/// Heart in the recipe detail AppBar that saves or removes a favorite.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.recipe});

  final Recipe recipe;

  void _toggle(BuildContext context, WidgetRef ref, bool isFavorite) {
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(favoritesRepositoryProvider);
    // Not awaited: Firestore applies the write locally and syncs later.
    final write = isFavorite
        ? repository.remove(uid, recipe.id)
        : repository.add(uid, recipe);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          isFavorite ? 'Quitada de favoritos' : 'Guardada en favoritos',
        ),
      ),
    );
    write.catchError((_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('No se pudo actualizar favoritos')),
      );
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoriteIdsProvider).contains(recipe.id);
    return IconButton(
      tooltip: isFavorite ? 'Quitar de favoritos' : 'Guardar en favoritos',
      icon: Icon(
        isFavorite ? Icons.favorite : Icons.favorite_border,
        color: isFavorite ? Colors.red : null,
      ),
      onPressed: () => _toggle(context, ref, isFavorite),
    );
  }
}
