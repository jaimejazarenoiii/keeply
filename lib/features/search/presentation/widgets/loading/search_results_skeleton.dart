import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/dashboard/presentation/widgets/loading/dashboard_shimmer.dart';
import 'package:keeply/features/search/presentation/widgets/loading/search_card_skeleton.dart';

class SearchResultsSkeleton extends StatelessWidget {
  const SearchResultsSkeleton({super.key, this.count = 6});

  final int count;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return DashboardShimmer(
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            const SearchCardSkeleton(),
            if (i < count - 1) SizedBox(height: spacing.md),
          ],
        ],
      ),
    );
  }
}
