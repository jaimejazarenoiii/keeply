import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class SearchResultViewData extends Equatable {
  const SearchResultViewData({
    required this.node,
    required this.typeLabel,
    required this.typeIcon,
    required this.title,
    this.thumbnailUrl,
    this.description,
    this.tags = const [],
    this.hierarchyPath,
    this.relativeUpdated,
    this.quantity,
    this.metadataLine,
  });

  factory SearchResultViewData.fromNode(
    StorageNode node, {
    String? hierarchyPath,
  }) {
    final sortedImages = [...node.images]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    final tags = node.tags.isNotEmpty
        ? node.tags
        : (node.metadata['tags'] is List
              ? (node.metadata['tags'] as List).whereType<String>().toList()
              : const <String>[]);

    final description = node.description ??
        (node.metadata['description'] as String?);

    return SearchResultViewData(
      node: node,
      typeLabel: switch (node.type) {
        NodeType.space => 'Space',
        NodeType.container => 'Container',
        NodeType.item => 'Item',
      },
      typeIcon: switch (node.type) {
        NodeType.space => Icons.grid_view,
        NodeType.container => Icons.inventory_2_outlined,
        NodeType.item => Icons.inventory_outlined,
      },
      title: node.name,
      thumbnailUrl: sortedImages.isEmpty ? null : sortedImages.first.url,
      description: description?.trim().isEmpty ?? true ? null : description?.trim(),
      tags: tags,
      hierarchyPath: hierarchyPath,
      relativeUpdated: _relativeUpdated(node.updatedAt),
      quantity: node.type == NodeType.item && (node.quantity ?? 0) > 0
          ? node.quantity
          : null,
      metadataLine: _metadataLine(node),
    );
  }

  final StorageNode node;
  final String typeLabel;
  final IconData typeIcon;
  final String title;
  final String? thumbnailUrl;
  final String? description;
  final List<String> tags;
  final String? hierarchyPath;
  final String? relativeUpdated;
  final int? quantity;
  final String? metadataLine;

  int get tagOverflow {
    if (tags.length <= 3) return 0;
    return tags.length - 3;
  }

  List<String> get visibleTags => tags.take(3).toList();

  @override
  List<Object?> get props => [
    node.id,
    title,
    thumbnailUrl,
    description,
    tags,
    hierarchyPath,
    relativeUpdated,
    quantity,
    metadataLine,
  ];
}

String? _relativeUpdated(DateTime? updatedAt) {
  if (updatedAt == null) return null;
  final diff = DateTime.now().difference(updatedAt);
  if (diff.inDays > 0) return '${diff.inDays}d ago';
  if (diff.inHours > 0) return '${diff.inHours}h ago';
  if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
  return 'Just now';
}

String? _metadataLine(StorageNode node) {
  if (node.type == NodeType.item && (node.quantity ?? 0) > 0) {
    return 'Qty ${node.quantity}';
  }
  return null;
}
