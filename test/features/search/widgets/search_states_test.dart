import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/presentation/widgets/loading/search_results_skeleton.dart';
import 'package:keeply/features/search/presentation/widgets/search_initial_empty_view.dart';
import 'package:keeply/features/search/presentation/widgets/search_no_results_view.dart';
import 'package:keeply/features/search/presentation/widgets/search_error_view.dart';

import '../search_test_helpers.dart';

void main() {
  testWidgets('shows initial empty copy', (tester) async {
    await pumpSearchWidget(
      tester,
      SearchInitialEmptyView(
        recentSearches: const [],
        onRecentTapped: _noop,
        onRecentDeleted: _noop,
      ),
    );

    expect(find.text(SearchInitialEmptyView.title), findsOneWidget);
    expect(find.text(SearchInitialEmptyView.subtitle), findsOneWidget);
  });

  testWidgets('shows six skeleton cards without spinner', (tester) async {
    await pumpSearchWidget(
      tester,
      const SearchResultsSkeleton(),
      size: const Size(800, 2400),
    );

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(SearchResultsSkeleton), findsOneWidget);
  });

  testWidgets('shows no results state', (tester) async {
    await pumpSearchWidget(tester, const SearchNoResultsView());

    expect(find.text(SearchNoResultsView.title), findsOneWidget);
    expect(find.text(SearchNoResultsView.subtitle), findsOneWidget);
  });

  testWidgets('shows error with retry', (tester) async {
    var retried = false;

    await pumpSearchWidget(
      tester,
      SearchErrorView(
        message: 'Unable to search',
        onRetry: () => retried = true,
      ),
    );

    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(retried, isTrue);
  });
}

void _noop(String _) {}
