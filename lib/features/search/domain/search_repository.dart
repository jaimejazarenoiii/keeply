import 'package:dio/dio.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/domain/entities/search_result_page.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

abstract class SearchRepository {
  Future<SearchResultPage> search({
    required String query,
    SearchFilter filter = SearchFilter.all,
    int limit = 20,
    int offset = 0,
    CancelToken? cancelToken,
  });

  Future<String?> resolveHierarchyPath(StorageNode node);

  SearchResultViewData mapToViewData(StorageNode node, {String? hierarchyPath});

  void clearCache();
}
