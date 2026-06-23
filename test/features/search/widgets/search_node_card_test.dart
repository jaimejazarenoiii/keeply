import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/search/presentation/widgets/search_node_card.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

import '../search_test_helpers.dart';

void main() {
  testWidgets('shows badge, hierarchy, and tags', (tester) async {
    final result = SearchResultViewData.fromNode(
      const StorageNode(
        id: 'item-1',
        type: NodeType.item,
        name: 'Cord',
        spaceId: 'space-1',
        tags: ['power', 'outdoor'],
        description: 'Heavy-duty cord',
        quantity: 2,
      ),
      hierarchyPath: 'Home > Garage',
    );

    await pumpSearchWidget(
      tester,
      SearchNodeCard(result: result, onTap: () {}),
    );

    expect(find.text('Cord'), findsOneWidget);
    expect(find.text('Item'), findsOneWidget);
    expect(find.text('Home > Garage'), findsOneWidget);
    expect(find.text('#power'), findsOneWidget);
    expect(find.text('Heavy-duty cord'), findsOneWidget);
  });
}
