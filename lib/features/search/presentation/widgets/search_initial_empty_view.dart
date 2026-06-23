import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/domain/entities/recent_search_entry.dart';
import 'package:keeply/features/search/presentation/widgets/search_recent_section.dart';

class SearchInitialEmptyView extends StatelessWidget {
  const SearchInitialEmptyView({
    super.key,
    required this.recentSearches,
    required this.onRecentTapped,
    required this.onRecentDeleted,
  });

  static const title = 'Find anything instantly';
  static const subtitle = 'Search by name, description, or tags.';

  final List<RecentSearchEntry> recentSearches;
  final ValueChanged<String> onRecentTapped;
  final ValueChanged<String> onRecentDeleted;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;
    final colors = AppTheme.tokens.colors;

    return Column(
      children: [
        Icon(Icons.search, size: 72, color: colors.primary),
        SizedBox(height: spacing.lg),
        Text(
          title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: colors.secondary,
            fontWeight: FontWeight.w600,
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
        if (recentSearches.isNotEmpty) ...[
          SizedBox(height: spacing.xl),
          SearchRecentSection(
            entries: recentSearches,
            onTapped: onRecentTapped,
            onDeleted: onRecentDeleted,
          ),
        ],
      ],
    );
  }
}
