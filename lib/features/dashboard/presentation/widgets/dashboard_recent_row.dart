import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_base.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_thumbnail.dart';

export 'package:keeply/shared/widgets/node_cards/node_card_thumbnail.dart'
    show kDashboardNodePlaceholder, kNodeCardPlaceholder;

List<Widget> separatedRecentRows(List<Widget> rows) {
  if (rows.isEmpty) return const [];

  final divider = Divider(
    height: 1,
    color: AppTheme.tokens.colors.divider,
  );

  return [
    for (var i = 0; i < rows.length; i++) ...[
      rows[i],
      if (i < rows.length - 1) divider,
    ],
  ];
}

class DashboardRecentRow extends StatelessWidget {
  const DashboardRecentRow({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.semanticsLabel,
    this.imageAsset = kNodeCardPlaceholder,
    this.imageUrl,
  });

  static const imageWidth = NodeCardThumbnail.rowWidth;
  static const imageHeight = NodeCardThumbnail.rowHeight;
  static const imageRadius = NodeCardThumbnail.rowRadius;

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String semanticsLabel;
  final String imageAsset;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    return NodeCardBase(
      layout: NodeCardLayout.horizontal,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      semanticsLabel: semanticsLabel,
      imageUrl: imageUrl,
      imageAsset: imageAsset,
      showTrailingArrow: true,
    );
  }
}
