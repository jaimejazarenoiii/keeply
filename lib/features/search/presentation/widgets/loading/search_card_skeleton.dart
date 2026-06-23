import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/dashboard/presentation/widgets/loading/dashboard_skeleton_box.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_thumbnail.dart';

class SearchCardSkeleton extends StatelessWidget {
  const SearchCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;
    final radius = AppTheme.tokens.radius.md;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.tokens.colors.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: AppTheme.tokens.colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(spacing.md, spacing.md, spacing.md, 0),
            child: const Row(
              children: [
                DashboardSkeletonBox(height: 24, width: 80, radius: 12),
                Spacer(),
                DashboardSkeletonBox(height: 16, width: 48, radius: 8),
              ],
            ),
          ),
          const DashboardSkeletonBox(
            height: NodeCardThumbnail.fullWidthCardHeight,
            width: double.infinity,
          ),
          Padding(
            padding: EdgeInsets.all(spacing.md),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardSkeletonBox(height: 20, width: 180),
                SizedBox(height: 8),
                DashboardSkeletonBox(height: 14, width: double.infinity),
                SizedBox(height: 6),
                DashboardSkeletonBox(height: 14, width: 220),
                SizedBox(height: 12),
                Row(
                  children: [
                    DashboardSkeletonBox(height: 20, width: 56, radius: 10),
                    SizedBox(width: 8),
                    DashboardSkeletonBox(height: 20, width: 56, radius: 10),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
