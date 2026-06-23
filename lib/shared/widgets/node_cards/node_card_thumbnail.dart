import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

const kNodeCardPlaceholder = 'assets/images/space_placeholder.jpg';

/// Backward-compatible alias used by dashboard widgets.
const kDashboardNodePlaceholder = kNodeCardPlaceholder;

class NodeCardThumbnail extends StatelessWidget {
  const NodeCardThumbnail({
    super.key,
    required this.height,
    this.width,
    this.imageUrl,
    this.imageAsset = kNodeCardPlaceholder,
    this.borderRadius = 0,
    this.heroTag,
    this.placeholderIcon,
  });

  static const rowWidth = 80.0;
  static const rowHeight = 64.0;
  static const rowRadius = 14.0;
  static const cardHeight = 128.0;
  static const fullWidthCardHeight = 160.0;

  final double? width;
  final double height;
  final String? imageUrl;
  final String imageAsset;
  final double borderRadius;
  final String? heroTag;
  final IconData? placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final image = _buildImage();
    final clipped = borderRadius > 0
        ? ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: image,
          )
        : image;

    final sized = SizedBox(
      width: width,
      height: height,
      child: clipped,
    );

    if (heroTag != null) {
      return Hero(tag: heroTag!, child: sized);
    }
    return sized;
  }

  Widget _buildImage() {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: imageUrl!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => _assetOrIcon(),
      );
    }
    return _assetOrIcon();
  }

  Widget _assetOrIcon() {
    if (placeholderIcon != null) {
      return ColoredBox(
        color: const Color(0xFFDCFCE7),
        child: Center(
          child: Icon(placeholderIcon, size: 32, color: const Color(0xFF16A34A)),
        ),
      );
    }
    return Image.asset(
      imageAsset,
      width: width,
      height: height,
      fit: BoxFit.cover,
    );
  }
}
