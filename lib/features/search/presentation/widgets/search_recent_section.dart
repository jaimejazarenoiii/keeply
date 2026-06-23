import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/domain/entities/recent_search_entry.dart';

class SearchRecentSection extends StatelessWidget {
  const SearchRecentSection({
    super.key,
    required this.entries,
    required this.onTapped,
    required this.onDeleted,
  });

  final List<RecentSearchEntry> entries;
  final ValueChanged<String> onTapped;
  final ValueChanged<String> onDeleted;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Searches',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        SizedBox(height: spacing.sm),
        for (final entry in entries)
          _RecentRow(
            query: entry.query,
            onTap: () => onTapped(entry.query),
            onDelete: () => onDeleted(entry.query),
          ),
      ],
    );
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({
    required this.query,
    required this.onTap,
    required this.onDelete,
  });

  final String query;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Recent search $query',
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(query),
        onTap: onTap,
        trailing: Semantics(
          button: true,
          label: 'Delete recent search $query',
          child: IconButton(
            icon: const Icon(Icons.close),
            onPressed: onDelete,
          ),
        ),
      ),
    );
  }
}
