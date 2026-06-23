import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_base.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_tags.dart';
import 'package:keeply/shared/widgets/node_cards/node_hierarchy_path.dart';
import 'package:keeply/shared/widgets/node_cards/node_type_badge.dart';

class SearchNodeCard extends StatelessWidget {
  const SearchNodeCard({
    super.key,
    required this.result,
    required this.onTap,
  });

  final SearchResultViewData result;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;
    final node = result.node;

    return NodeCardBase(
      layout: NodeCardLayout.vertical,
      title: result.title,
      description: result.description,
      onTap: onTap,
      useTapScale: true,
      semanticsLabel:
          'Search result, ${result.typeLabel} ${result.title}${result.hierarchyPath != null ? ', located in ${result.hierarchyPath}' : ''}',
      imageUrl: result.thumbnailUrl,
      placeholderIcon: result.typeIcon,
      thumbnailHeroTag: result.thumbnailUrl != null
          ? 'search-thumb-${node.id}'
          : null,
      width: double.infinity,
      header: Row(
        children: [
          NodeTypeBadge(type: node.type),
          const Spacer(),
          if (result.relativeUpdated != null)
            Text(
              result.relativeUpdated!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.tokens.colors.textTertiary,
              ),
            ),
        ],
      ),
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (result.tags.isNotEmpty) ...[
            NodeCardTags(tags: result.tags),
            SizedBox(height: spacing.sm),
          ],
          if (result.hierarchyPath != null && result.hierarchyPath!.isNotEmpty)
            NodeHierarchyPath(path: result.hierarchyPath!),
          if (result.metadataLine != null) ...[
            SizedBox(height: spacing.xs),
            Text(
              result.metadataLine!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppTheme.tokens.colors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
