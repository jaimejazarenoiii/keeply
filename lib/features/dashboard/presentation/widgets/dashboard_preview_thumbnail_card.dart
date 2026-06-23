import 'package:flutter/material.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_base.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_thumbnail.dart';

class DashboardPreviewThumbnailCard extends StatelessWidget {
  const DashboardPreviewThumbnailCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.semanticsLabel,
    this.imageUrl,
    this.imageAsset = kNodeCardPlaceholder,
    this.width = defaultCardWidth,
  });

  static const defaultCardWidth = NodeCardBase.defaultCardWidth;
  static const imageHeight = NodeCardThumbnail.cardHeight;
  static const fullWidthImageHeight = NodeCardThumbnail.fullWidthCardHeight;
  static const shadowPadding = NodeCardBase.shadowPadding;
  static const listHeight = NodeCardBase.listHeight;
  static const fullWidthListHeight = NodeCardBase.fullWidthListHeight;

  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String semanticsLabel;
  final String? imageUrl;
  final String imageAsset;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return NodeCardBase(
      layout: NodeCardLayout.vertical,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      semanticsLabel: semanticsLabel,
      imageUrl: imageUrl,
      imageAsset: imageAsset,
      width: width,
    );
  }
}
