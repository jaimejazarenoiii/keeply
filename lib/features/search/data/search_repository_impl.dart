import 'package:dio/dio.dart';
import 'package:keeply/features/search/data/search_api.dart';
import 'package:keeply/features/search/data/search_hierarchy_resolver.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/domain/entities/search_result_page.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class SearchRepositoryImpl implements SearchRepository {
  SearchRepositoryImpl({
    required SearchApi api,
    required SearchHierarchyResolver hierarchyResolver,
  }) : _api = api,
       _hierarchyResolver = hierarchyResolver;

  final SearchApi _api;
  final SearchHierarchyResolver _hierarchyResolver;
  final _cache = <String, SearchResultPage>{};

  @override
  Future<SearchResultPage> search({
    required String query,
    SearchFilter filter = SearchFilter.all,
    int limit = 20,
    int offset = 0,
    CancelToken? cancelToken,
  }) async {
    final normalized = query.trim();
    final key = _cacheKey(normalized, filter, offset, limit);
    final cached = _cache[key];
    if (cached != null && cancelToken == null) return cached;

    final results = await _api.search(
      query: normalized,
      filter: filter,
      limit: limit,
      offset: offset,
      cancelToken: cancelToken,
    );

    final page = SearchResultPage(
      results: results,
      offset: offset,
      limit: limit,
    );
    _cache[key] = page;
    return page;
  }

  @override
  Future<String?> resolveHierarchyPath(StorageNode node) =>
      _hierarchyResolver.resolvePath(node);

  @override
  SearchResultViewData mapToViewData(
    StorageNode node, {
    String? hierarchyPath,
  }) => SearchResultViewData.fromNode(node, hierarchyPath: hierarchyPath);

  @override
  void clearCache() => _cache.clear();

  String _cacheKey(
    String query,
    SearchFilter filter,
    int offset,
    int limit,
  ) => '${query.toLowerCase()}|${filter.name}|$offset|$limit';
}
