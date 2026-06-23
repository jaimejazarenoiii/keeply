import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class NodeTypeBadge extends StatelessWidget {
  const NodeTypeBadge({
    super.key,
    required this.type,
  });

  final NodeType type;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.tokens.colors;
    final (icon, label) = switch (type) {
      NodeType.space => (Icons.grid_view, 'Space'),
      NodeType.container => (Icons.inventory_2_outlined, 'Container'),
      NodeType.item => (Icons.inventory_outlined, 'Item'),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.primaryLight,
        borderRadius: BorderRadius.circular(AppTheme.tokens.radius.pill),
        border: Border.all(color: colors.primary.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: colors.primaryDark),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colors.primaryDark,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
