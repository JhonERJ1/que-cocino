import 'package:material_ui/material_ui.dart';

import '../../../../core/constants.dart';
import '../../domain/recipe_match.dart';

class RecipeMatchCard extends StatelessWidget {
  const RecipeMatchCard({super.key, required this.match, required this.onTap});

  final RecipeMatch match;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final recipe = match.recipe;
    final missingText = match.missing.isEmpty
        ? '¡Tienes todo!'
        : 'Te falta: ${match.missing.map((i) => i.name.toLowerCase()).join(', ')}';
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              MatchIndicator(percent: match.percent),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(recipe.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      '${recipe.prepTimeMin} min · ${recipe.difficulty}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      missingText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: match.missing.isEmpty
                            ? Colors.green.shade700
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular progress with the match percent always visible.
class MatchIndicator extends StatelessWidget {
  const MatchIndicator({super.key, required this.percent});

  final int percent;

  Color get _color {
    if (percent >= highMatchPercent) return Colors.green;
    if (percent >= minMatchPercent) return Colors.amber;
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 56,
      height: 56,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: percent / 100,
            strokeWidth: 5,
            color: _color,
            backgroundColor: _color.withValues(alpha: 0.2),
          ),
          Center(
            child: Text(
              '$percent%',
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
