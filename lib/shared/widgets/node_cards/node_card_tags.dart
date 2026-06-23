import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';

class NodeCardTags extends StatelessWidget {
  const NodeCardTags({
    super.key,
    required this.tags,
    this.maxVisible = 3,
  });

  final List<String> tags;
  final int maxVisible;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();

    final visible = tags.take(maxVisible).toList();
    final overflow = tags.length - visible.length;
    final colors = AppTheme.tokens.colors;
    final spacing = AppTheme.tokens.spacing;

    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.xs,
      children: [
        for (final tag in visible)
          Text(
            '#$tag',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.primaryDark,
              fontWeight: FontWeight.w500,
            ),
          ),
        if (overflow > 0)
          Text(
            '+$overflow',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.textTertiary,
            ),
          ),
      ],
    );
  }
}
