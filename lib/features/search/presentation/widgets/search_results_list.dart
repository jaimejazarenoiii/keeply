import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/search/presentation/widgets/search_animation_specs.dart';
import 'package:keeply/features/search/presentation/widgets/search_node_card.dart';
import 'package:keeply/features/search/presentation/widgets/search_pagination_footer.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class SearchResultsList extends StatelessWidget {
  const SearchResultsList({
    super.key,
    required this.results,
    required this.hasMore,
    required this.isLoadingMore,
    required this.onLoadMore,
  });

  final List<SearchResultViewData> results;
  final bool hasMore;
  final bool isLoadingMore;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return ListView.separated(
      padding: EdgeInsets.zero,
      itemCount: results.length + 1,
      separatorBuilder: (_, __) => SizedBox(height: spacing.md),
      itemBuilder: (context, index) {
        if (index == results.length) {
          return SearchPaginationFooter(
            hasMore: hasMore,
            isLoadingMore: isLoadingMore,
            onLoadMore: onLoadMore,
          );
        }

        final result = results[index];
        return SearchNodeCard(
          result: result,
          onTap: () => _openNode(context, result),
        )
            .animate(
              delay: Duration(
                milliseconds:
                    SearchAnimationSpecs.resultStagger.inMilliseconds * index,
              ),
            )
            .fadeIn(duration: SearchAnimationSpecs.resultDuration)
            .slideY(
              begin: 0.05,
              end: 0,
              duration: SearchAnimationSpecs.resultDuration,
              curve: Curves.easeOut,
            );
      },
    );
  }

  void _openNode(BuildContext context, SearchResultViewData result) {
    final route = switch (result.node.type) {
      NodeType.space => '/spaces/${result.node.id}',
      NodeType.container => '/containers/${result.node.id}',
      NodeType.item => '/items/${result.node.id}',
    };
    context.push(route);
  }
}
