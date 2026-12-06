import 'package:material_ui/material_ui.dart';

/// Recipes have no images: show the title's initial instead.
class RecipeAvatar extends StatelessWidget {
  const RecipeAvatar({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return CircleAvatar(
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
      child: Text(title.isEmpty ? '?' : title.characters.first.toUpperCase()),
    );
  }
}
