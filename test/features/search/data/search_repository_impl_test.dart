import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keeply/features/search/data/search_api.dart';
import 'package:keeply/features/search/data/search_hierarchy_resolver.dart';
import 'package:keeply/features/search/data/search_repository_impl.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';
import 'package:mocktail/mocktail.dart';

class MockSearchApi extends Mock implements SearchApi {}

class MockHierarchyResolver extends Mock implements SearchHierarchyResolver {}

void main() {
  setUpAll(() {
    registerFallbackValue(SearchFilter.all);
    registerFallbackValue(CancelToken());
  });

  late MockSearchApi api;
  late MockHierarchyResolver resolver;
  late SearchRepositoryImpl repository;

  setUp(() {
    api = MockSearchApi();
    resolver = MockHierarchyResolver();
    repository = SearchRepositoryImpl(api: api, hierarchyResolver: resolver);
  });

  test('maps hasMore when page is full', () async {
    final nodes = List.generate(
      20,
      (i) => StorageNode(
        id: 'item-$i',
        type: NodeType.item,
        name: 'Item $i',
        spaceId: 'space-1',
      ),
    );

    when(
      () => api.search(
        query: any(named: 'query'),
        filter: any(named: 'filter'),
        limit: any(named: 'limit'),
        offset: any(named: 'offset'),
        cancelToken: any(named: 'cancelToken'),
      ),
    ).thenAnswer((_) async => nodes);

    final page = await repository.search(query: 'cord');
    expect(page.hasMore, isTrue);
    expect(page.results.length, 20);
  });

  test('returns cached page for identical query', () async {
    when(
      () => api.search(
        query: 'office',
        filter: SearchFilter.all,
        limit: 20,
        offset: 0,
        cancelToken: null,
      ),
    ).thenAnswer(
      (_) async => [
        const StorageNode(
          id: 'space-1',
          type: NodeType.space,
          name: 'Office',
          spaceId: 'space-1',
        ),
      ],
    );

    await repository.search(query: 'office');
    await repository.search(query: 'office');

    verify(
      () => api.search(
        query: 'office',
        filter: SearchFilter.all,
        limit: 20,
        offset: 0,
        cancelToken: null,
      ),
    ).called(1);
  });
}
