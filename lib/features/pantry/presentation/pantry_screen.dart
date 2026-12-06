import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/loading_view.dart';
import '../../../core/widgets/logout_button.dart';
import '../../auth/data/auth_repository.dart';
import '../../catalog/data/catalog_repository.dart';
import '../data/pantry_repository.dart';
import '../domain/pantry_item.dart';
import 'add_ingredient_sheet.dart';

class PantryScreen extends ConsumerStatefulWidget {
  const PantryScreen({super.key});

  @override
  ConsumerState<PantryScreen> createState() => _PantryScreenState();
}

class _PantryScreenState extends ConsumerState<PantryScreen> {
  /// Items removed while Firestore confirms, so Dismissible leaves the tree.
  final Set<String> _removed = {};

  Future<void> _addIngredient() async {
    final messenger = ScaffoldMessenger.of(context);
    final ingredients = await ref.read(ingredientsProvider.future);
    if (!mounted) return;
    final selected = await AddIngredientSheet.show(context, ingredients);
    final uid = ref.read(currentUserIdProvider);
    if (selected == null || uid == null) return;

    final items = ref.read(pantryItemsProvider).value ?? const [];
    if (containsIngredient(items, selected.id)) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Ya está en tu despensa')),
      );
      return;
    }
    // Not awaited: the write completes offline and the stream updates the UI.
    ref.read(pantryRepositoryProvider).add(uid, selected).catchError((_) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo agregar ${selected.name}')),
      );
    });
  }

  void _remove(PantryItem item) {
    final uid = ref.read(currentUserIdProvider);
    if (uid == null) return;
    setState(() => _removed.add(item.ingredientId));
    final messenger = ScaffoldMessenger.of(context);
    messenger.showSnackBar(
      SnackBar(content: Text('${item.name} eliminado de tu despensa')),
    );
    ref
        .read(pantryRepositoryProvider)
        .remove(uid, item.ingredientId)
        .catchError((_) {
          messenger.showSnackBar(
            SnackBar(content: Text('No se pudo eliminar ${item.name}')),
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    final pantry = ref.watch(pantryItemsProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Despensa'),
        actions: const [LogoutButton()],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Agregar ingrediente',
        onPressed: () => _addIngredient(),
        child: const Icon(Icons.add),
      ),
      body: pantry.when(
        loading: () => const LoadingView(),
        error: (_, _) =>
            const ErrorView(message: 'No se pudo cargar tu despensa'),
        data: (allItems) {
          final ids = allItems.map((i) => i.ingredientId).toSet();
          _removed.retainWhere(ids.contains);
          final items = allItems
              .where((i) => !_removed.contains(i.ingredientId))
              .toList();
          if (items.isEmpty) {
            return const EmptyState(
              icon: Icons.kitchen_outlined,
              message: 'Agrega tu primer ingrediente',
            );
          }
          final groups = groupByCategory(items, ingredientCategories);
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final entry in groups.entries) ...[
                _CategoryHeader(entry.key),
                for (final item in entry.value)
                  Dismissible(
                    key: ValueKey(item.ingredientId),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: const Icon(Icons.delete_outline),
                    ),
                    onDismissed: (_) => _remove(item),
                    child: ListTile(
                      title: Text(item.name),
                      trailing: IconButton(
                        tooltip: 'Eliminar',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _remove(item),
                      ),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryHeader extends StatelessWidget {
  const _CategoryHeader(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
