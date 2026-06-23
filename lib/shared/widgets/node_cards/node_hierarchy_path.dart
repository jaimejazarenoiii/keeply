import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';

class NodeHierarchyPath extends StatelessWidget {
  const NodeHierarchyPath({
    super.key,
    required this.path,
  });

  final String path;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return const SizedBox.shrink();

    return Text(
      path,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppTheme.tokens.colors.textTertiary,
      ),
    );
  }
}
