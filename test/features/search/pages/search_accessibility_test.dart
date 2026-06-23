import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../search_test_helpers.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

class MockRecentSearchStore extends Mock implements RecentSearchStore {}

void main() {
  testWidgets('exposes search semantics labels', (tester) async {
    final repository = MockSearchRepository();
    final recentStore = MockRecentSearchStore();
    when(() => recentStore.load()).thenReturn(const []);

    await pumpSearchPage(
      tester,
      repository: repository,
      recentSearchStore: recentStore,
    );

    expect(find.bySemanticsLabel('Search stored items'), findsOneWidget);
    expect(find.bySemanticsLabel('Go back'), findsOneWidget);
  });
}
