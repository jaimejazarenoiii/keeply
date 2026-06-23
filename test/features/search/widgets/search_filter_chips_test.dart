import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/presentation/widgets/search_filter_chips.dart';

import '../search_test_helpers.dart';

void main() {
  testWidgets('renders all filter chips and selects containers', (tester) async {
    var selected = SearchFilter.all;

    await pumpSearchWidget(
      tester,
      SearchFilterChips(
        selected: selected,
        onSelected: (filter) => selected = filter,
      ),
    );

    expect(find.text('All'), findsOneWidget);
    expect(find.text('Containers'), findsOneWidget);

    await tester.tap(find.text('Containers'));
    await tester.pump();

    expect(selected, SearchFilter.containers);
  });
}
