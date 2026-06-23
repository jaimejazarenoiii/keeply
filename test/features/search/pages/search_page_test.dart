import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:keeply/features/search/presentation/widgets/search_initial_empty_view.dart';
import 'package:mocktail/mocktail.dart';

import '../search_test_helpers.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

class MockRecentSearchStore extends Mock implements RecentSearchStore {}

void main() {
  late MockSearchRepository repository;
  late MockRecentSearchStore recentStore;

  setUp(() {
    repository = MockSearchRepository();
    recentStore = MockRecentSearchStore();
    when(() => recentStore.load()).thenReturn(const []);
  });

  testWidgets('shows initial empty state', (tester) async {
    await pumpSearchPage(
      tester,
      repository: repository,
      recentSearchStore: recentStore,
    );

    expect(find.text(SearchInitialEmptyView.title), findsOneWidget);
  });
}
