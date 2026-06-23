import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/core/theme/app_theme.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:keeply/features/search/presentation/bloc/search_bloc.dart';
import 'package:keeply/features/search/presentation/pages/search_page.dart';
import 'package:keeply/features/search/presentation/widgets/search_animation_specs.dart';

Future<void> pumpSearchWidget(
  WidgetTester tester,
  Widget child, {
  Size? size,
}) async {
  if (size != null) {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
  }
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: child),
    ),
  );
}

Future<void> pumpSearchPage(
  WidgetTester tester, {
  required SearchRepository repository,
  required RecentSearchStore recentSearchStore,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: BlocProvider(
        create: (_) => SearchBloc(
          repository: repository,
          recentSearchStore: recentSearchStore,
        )..add(const SearchStarted()),
        child: const SearchPage(),
      ),
    ),
  );
  await settleSearchAnimations(tester);
}

Future<void> settleSearchAnimations(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(SearchAnimationSpecs.pageEntryDuration);
  await tester.pump(SearchAnimationSpecs.pageEntryStagger);
  await tester.pump(SearchAnimationSpecs.pageEntryDuration);
}
