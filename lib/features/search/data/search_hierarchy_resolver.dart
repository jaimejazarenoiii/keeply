import 'package:keeply/features/storage/domain/entities/storage_node.dart';
import 'package:keeply/features/storage/domain/storage_repository.dart';

class SearchHierarchyResolver {
  SearchHierarchyResolver(this._storage);

  final StorageRepository _storage;
  final _nameCache = <String, String>{};

  Future<String?> resolvePath(StorageNode node) async {
    try {
      if (node.type == NodeType.space) {
        return node.name;
      }

      final segments = <String>[];

      final spaceName = await _nameForSpace(node.spaceId);
      if (spaceName != null) segments.add(spaceName);

      if (node.type == NodeType.container && node.parentId == node.spaceId) {
        return segments.join(' > ');
      }

      if (node.type == NodeType.item || node.type == NodeType.container) {
        final parentId = node.parentId;
        if (parentId != null &&
            parentId.isNotEmpty &&
            parentId != node.spaceId) {
          final parentName = await _nameForContainer(parentId);
          if (parentName != null) segments.add(parentName);
        }
      }

      if (segments.isEmpty) return null;
      return segments.join(' > ');
    } on Object {
      return null;
    }
  }

  Future<String?> _nameForSpace(String spaceId) async {
    if (spaceId.isEmpty) return null;
    final cached = _nameCache['space:$spaceId'];
    if (cached != null) return cached;

    try {
      final tree = await _storage.getSpaceTree(spaceId, depth: 1);
      _nameCache['space:$spaceId'] = tree.name;
      return tree.name;
    } on Object {
      return null;
    }
  }

  Future<String?> _nameForContainer(String containerId) async {
    if (containerId.isEmpty) return null;
    final cached = _nameCache['container:$containerId'];
    if (cached != null) return cached;

    try {
      final tree = await _storage.getContainerTree(containerId, depth: 1);
      _nameCache['container:$containerId'] = tree.name;
      return tree.name;
    } on Object {
      return null;
    }
  }
}
