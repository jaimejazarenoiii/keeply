import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';

class SearchNoResultsView extends StatelessWidget {
  const SearchNoResultsView({super.key});

  static const title = 'No results found';
  static const subtitle = 'Try another keyword or check your spelling.';

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;
    final colors = AppTheme.tokens.colors;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.search_off, size: 72, color: colors.textTertiary),
        SizedBox(height: spacing.lg),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.secondary,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: spacing.sm),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: colors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
