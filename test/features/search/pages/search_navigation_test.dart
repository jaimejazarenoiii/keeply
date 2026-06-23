import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:keeply/features/search/presentation/bloc/search_bloc.dart';
import 'package:keeply/features/search/presentation/pages/search_page.dart';
import 'package:mocktail/mocktail.dart';

import '../search_test_helpers.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

class MockRecentSearchStore extends Mock implements RecentSearchStore {}

void main() {
  testWidgets('search page is reachable from router path', (tester) async {
    final repository = MockSearchRepository();
    final recentStore = MockRecentSearchStore();
    when(() => recentStore.load()).thenReturn(const []);

    final router = GoRouter(
      initialLocation: '/search',
      routes: [
        GoRoute(
          path: '/search',
          builder: (context, state) => BlocProvider(
            create: (_) => SearchBloc(
              repository: repository,
              recentSearchStore: recentStore,
            )..add(const SearchStarted()),
            child: const SearchPage(),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: router,
      ),
    );
    await settleSearchAnimations(tester);

    expect(find.byType(SearchPage), findsOneWidget);
  });
}
