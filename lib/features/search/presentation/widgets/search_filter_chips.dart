import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/presentation/widgets/search_animation_specs.dart';

class SearchFilterChips extends StatelessWidget {
  const SearchFilterChips({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final SearchFilter selected;
  final ValueChanged<SearchFilter> onSelected;

  static const filters = SearchFilter.values;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final filter in filters) ...[
            _FilterChip(
              label: filter.label,
              selected: selected == filter,
              onTap: () => onSelected(filter),
            ),
            if (filter != filters.last) SizedBox(width: spacing.sm),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = AppTheme.tokens;
    final colors = tokens.colors;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label filter',
      child: AnimatedContainer(
        duration: SearchAnimationSpecs.chipDuration,
        curve: Curves.easeOut,
        child: Material(
          color: selected ? colors.primaryLight : colors.surface,
          borderRadius: BorderRadius.circular(tokens.components.chipRadius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(tokens.components.chipRadius),
            child: Container(
              height: tokens.components.chipHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(tokens.components.chipRadius),
                border: Border.all(
                  color: selected ? colors.primary : colors.border,
                ),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: selected ? colors.primaryDark : colors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
