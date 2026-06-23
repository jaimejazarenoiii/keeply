import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

void main() {
  test('maps node tags description and quantity', () {
    final view = SearchResultViewData.fromNode(
      const StorageNode(
        id: 'item-1',
        type: NodeType.item,
        name: 'Cord',
        spaceId: 'space-1',
        tags: ['power', 'outdoor', 'extra'],
        description: 'Heavy-duty extension cord',
        quantity: 2,
        updatedAt: null,
      ),
      hierarchyPath: 'Home > Garage',
    );

    expect(view.title, 'Cord');
    expect(view.tags.length, 3);
    expect(view.description, 'Heavy-duty extension cord');
    expect(view.quantity, 2);
    expect(view.hierarchyPath, 'Home > Garage');
    expect(view.tagOverflow, 0);
  });
}
