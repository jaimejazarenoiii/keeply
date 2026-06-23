import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/shared/widgets/app_button.dart';

class SearchPaginationFooter extends StatelessWidget {
  const SearchPaginationFooter({
    super.key,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
  });

  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (!hasMore) return const SizedBox.shrink();

    final spacing = AppTheme.tokens.spacing;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.lg),
      child: Center(
        child: isLoadingMore
            ? const SizedBox(
                height: 40,
                width: 120,
                child: ColoredBox(color: Color(0xFFE2E8F0)),
              )
            : Semantics(
                button: true,
                label: 'Load more search results',
                child: AppButton(
                  label: 'Load More',
                  onPressed: onLoadMore,
                ),
              ),
      ),
    );
  }
}
