import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:keeply/features/search/domain/entities/recent_search_entry.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/domain/entities/search_result_page.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:keeply/features/search/presentation/bloc/search_bloc.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';
import 'package:mocktail/mocktail.dart';

class MockSearchRepository extends Mock implements SearchRepository {}

class MockRecentSearchStore extends Mock implements RecentSearchStore {}

void main() {
  late MockSearchRepository repository;
  late MockRecentSearchStore recentStore;

  const sampleNode = StorageNode(
    id: 'item-1',
    type: NodeType.item,
    name: 'Cable',
    spaceId: 'space-1',
  );

  setUpAll(() {
    registerFallbackValue(SearchFilter.all);
    registerFallbackValue(CancelToken());
    registerFallbackValue(sampleNode);
  });

  setUp(() {
    repository = MockSearchRepository();
    recentStore = MockRecentSearchStore();

    when(() => recentStore.load()).thenReturn(const []);
    when(() => recentStore.save(any())).thenAnswer((_) async => const []);
    when(() => recentStore.delete(any())).thenAnswer((_) async => const []);
    when(() => repository.resolveHierarchyPath(any())).thenAnswer((_) async => 'Home');
    when(
      () => repository.mapToViewData(any(), hierarchyPath: any(named: 'hierarchyPath')),
    ).thenAnswer(
      (invocation) => SearchResultViewData.fromNode(
        invocation.positionalArguments.first as StorageNode,
        hierarchyPath: invocation.namedArguments[#hierarchyPath] as String?,
      ),
    );
  });

  SearchBloc buildBloc() => SearchBloc(
    repository: repository,
    recentSearchStore: recentStore,
  );

  blocTest<SearchBloc, SearchState>(
    'debounces query and emits loaded results',
    build: buildBloc,
    act: (bloc) async {
      when(
        () => repository.search(
          query: 'cable',
          filter: SearchFilter.all,
          limit: 20,
          offset: 0,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const SearchResultPage(
          results: [sampleNode],
          offset: 0,
          limit: 20,
        ),
      );

      bloc.add(const QueryChanged('cable'));
      await Future<void>.delayed(const Duration(milliseconds: 450));
    },
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchLoaded>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'filter change re-queries with container type',
    build: buildBloc,
    seed: () => const SearchLoaded(
      data: SearchPageData(
        query: 'bin',
        filter: SearchFilter.all,
        results: [],
        hasMore: false,
      ),
      queryText: 'bin',
      filter: SearchFilter.all,
    ),
    act: (bloc) {
      when(
        () => repository.search(
          query: 'bin',
          filter: SearchFilter.containers,
          limit: 20,
          offset: 0,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const SearchResultPage(
          results: [
            StorageNode(
              id: 'container-1',
              type: NodeType.container,
              name: 'Bin',
              spaceId: 'space-1',
            ),
          ],
          offset: 0,
          limit: 20,
        ),
      );
      bloc.add(const FilterChanged(SearchFilter.containers));
    },
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchLoaded>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'load more appends results',
    build: buildBloc,
    seed: () => SearchLoaded(
      data: SearchPageData(
        query: 'cord',
        filter: SearchFilter.all,
        results: [
          SearchResultViewData.fromNode(sampleNode),
        ],
        hasMore: true,
      ),
      queryText: 'cord',
      filter: SearchFilter.all,
    ),
    act: (bloc) async {
      when(
        () => repository.search(
          query: 'cord',
          filter: SearchFilter.all,
          limit: 20,
          offset: 1,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const SearchResultPage(
          results: [
            StorageNode(
              id: 'item-2',
              type: NodeType.item,
              name: 'Cord 2',
              spaceId: 'space-1',
            ),
          ],
          offset: 1,
          limit: 20,
        ),
      );
      bloc.add(const LoadMoreRequested());
      await bloc.stream.firstWhere((s) => s is SearchLoaded && !(s as SearchLoaded).isLoadingMore);
    },
    verify: (bloc) {
      final state = bloc.state as SearchLoaded;
      expect(state.data.results.length, 2);
    },
  );

  blocTest<SearchBloc, SearchState>(
    'recent search tap loads query',
    build: buildBloc,
    act: (bloc) {
      when(
        () => repository.search(
          query: 'office',
          filter: SearchFilter.all,
          limit: 20,
          offset: 0,
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => const SearchResultPage(
          results: [],
          offset: 0,
          limit: 20,
        ),
      );
      bloc.add(const RecentSearchTapped('office'));
    },
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchEmpty>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'recent delete updates list',
    build: buildBloc,
    seed: () => SearchInitial(
      queryText: '',
      filter: SearchFilter.all,
      recentSearches: [
        RecentSearchEntry(
          query: 'office',
          searchedAt: DateTime(2026, 6, 5),
        ),
      ],
    ),
    act: (bloc) {
      when(() => recentStore.delete('office')).thenAnswer((_) async => const []);
      bloc.add(const RecentSearchDeleted('office'));
    },
    expect: () => [
      isA<SearchInitial>().having((s) => s.recentSearches, 'recents', isEmpty),
    ],
  );
}
