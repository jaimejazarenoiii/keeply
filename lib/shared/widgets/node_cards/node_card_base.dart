import 'package:flutter/material.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/shared/widgets/app_card_shadow.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_tap_scale.dart';
import 'package:keeply/shared/widgets/node_cards/node_card_thumbnail.dart';

enum NodeCardLayout { vertical, horizontal }

class NodeCardBase extends StatelessWidget {
  const NodeCardBase({
    super.key,
    required this.layout,
    required this.title,
    required this.onTap,
    required this.semanticsLabel,
    this.subtitle,
    this.description,
    this.imageUrl,
    this.imageAsset = kNodeCardPlaceholder,
    this.width,
    this.imageHeight,
    this.showShadow = true,
    this.showTrailingArrow = false,
    this.header,
    this.footer,
    this.thumbnailHeroTag,
    this.placeholderIcon,
    this.useTapScale = false,
  });

  static const defaultCardWidth = 200.0;
  static const shadowPadding = 8.0;
  static const listHeight = 236.0;
  static const fullWidthListHeight = 244.0;

  final NodeCardLayout layout;
  final String title;
  final String? subtitle;
  final String? description;
  final VoidCallback onTap;
  final String semanticsLabel;
  final String? imageUrl;
  final String imageAsset;
  final double? width;
  final double? imageHeight;
  final bool showShadow;
  final bool showTrailingArrow;
  final Widget? header;
  final Widget? footer;
  final String? thumbnailHeroTag;
  final IconData? placeholderIcon;
  final bool useTapScale;

  bool get _isFullWidth => width == double.infinity;

  double get _verticalImageHeight =>
      imageHeight ??
      (_isFullWidth
          ? NodeCardThumbnail.fullWidthCardHeight
          : NodeCardThumbnail.cardHeight);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.tokens.colors;
    final radius = AppTheme.tokens.radius.md;

    final content = layout == NodeCardLayout.vertical
        ? _buildVerticalContent(context)
        : _buildHorizontalContent(context);

    final card = Material(
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: useTapScale ? null : onTap, child: content),
    );

    final wrapped = useTapScale
        ? NodeCardTapScale(onTap: onTap, child: card)
        : card;

    final semantics = Semantics(
      button: true,
      label: semanticsLabel,
      child: showShadow && layout == NodeCardLayout.vertical
          ? Padding(
              padding: const EdgeInsets.only(bottom: shadowPadding),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: appThumbnailCardShadow(),
                ),
                child: wrapped,
              ),
            )
          : wrapped,
    );

    return semantics;
  }

  Widget _buildVerticalContent(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[
          Padding(
            padding: EdgeInsets.fromLTRB(spacing.md, spacing.md, spacing.md, 0),
            child: header!,
          ),
        ],
        NodeCardThumbnail(
          width: _isFullWidth ? double.infinity : width,
          height: _verticalImageHeight,
          imageUrl: imageUrl,
          imageAsset: imageAsset,
          heroTag: thumbnailHeroTag,
          placeholderIcon: placeholderIcon,
        ),
        Padding(
          padding: EdgeInsets.all(spacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _titleText(context),
              if (subtitle != null && subtitle!.isNotEmpty) ...[
                SizedBox(height: spacing.xs),
                _subtitleText(context, subtitle!),
              ],
              if (description != null && description!.isNotEmpty) ...[
                SizedBox(height: spacing.xs),
                _descriptionText(context, description!),
              ],
              if (footer != null) ...[
                SizedBox(height: spacing.sm),
                footer!,
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHorizontalContent(BuildContext context) {
    final spacing = AppTheme.tokens.spacing;
    final colors = AppTheme.tokens.colors;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[
            Padding(
              padding: EdgeInsets.only(bottom: spacing.sm),
              child: header!,
            ),
          ],
          Row(
            children: [
              NodeCardThumbnail(
                width: NodeCardThumbnail.rowWidth,
                height: NodeCardThumbnail.rowHeight,
                imageUrl: imageUrl,
                imageAsset: imageAsset,
                borderRadius: NodeCardThumbnail.rowRadius,
                heroTag: thumbnailHeroTag,
                placeholderIcon: placeholderIcon,
              ),
              SizedBox(width: spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _titleText(context, style: Theme.of(context).textTheme.bodyLarge),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      SizedBox(height: spacing.xs),
                      _subtitleText(
                        context,
                        subtitle!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                    if (description != null && description!.isNotEmpty) ...[
                      SizedBox(height: spacing.xs),
                      _descriptionText(context, description!),
                    ],
                    if (footer != null) ...[
                      SizedBox(height: spacing.sm),
                      footer!,
                    ],
                  ],
                ),
              ),
              if (showTrailingArrow)
                Icon(Icons.arrow_forward, size: 20, color: colors.textTertiary),
            ],
          ),
        ],
      ),
    );
  }

  Widget _titleText(BuildContext context, {TextStyle? style}) {
    return Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: (style ?? Theme.of(context).textTheme.titleMedium)?.copyWith(
        color: AppTheme.tokens.colors.secondary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _subtitleText(
    BuildContext context,
    String text, {
    TextStyle? style,
  }) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: (style ?? Theme.of(context).textTheme.bodySmall)?.copyWith(
        color: AppTheme.tokens.colors.textSecondary,
      ),
    );
  }

  Widget _descriptionText(BuildContext context, String text) {
    return Text(
      text,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: AppTheme.tokens.colors.textSecondary,
      ),
    );
  }
}
