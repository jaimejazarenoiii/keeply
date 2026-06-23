import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/presentation/widgets/search_pagination_footer.dart';

import '../search_test_helpers.dart';

void main() {
  testWidgets('shows load more when hasMore', (tester) async {
    var tapped = false;

    await pumpSearchWidget(
      tester,
      SearchPaginationFooter(
        hasMore: true,
        isLoadingMore: false,
        onLoadMore: () => tapped = true,
      ),
    );

    expect(find.text('Load More'), findsOneWidget);

    await tester.tap(find.text('Load More'));
    await tester.pump();

    expect(tapped, isTrue);
  });

  testWidgets('hides when no more results', (tester) async {
    await pumpSearchWidget(
      tester,
      SearchPaginationFooter(
        hasMore: false,
        isLoadingMore: false,
        onLoadMore: () {},
      ),
    );

    expect(find.text('Load More'), findsNothing);
  });
}
