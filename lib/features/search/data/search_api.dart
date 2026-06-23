import 'package:dio/dio.dart';
import 'package:keeply/core/error/api_exception.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class SearchApi {
  SearchApi(this._dio);
  final Dio _dio;

  Future<List<StorageNode>> search({
    required String query,
    SearchFilter filter = SearchFilter.all,
    int limit = 20,
    int offset = 0,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get<Object?>(
        '/search',
        queryParameters: {
          'q': query,
          if (filter.apiType != null) 'type': filter.apiType,
          'limit': limit,
          'offset': offset,
        },
        cancelToken: cancelToken,
      );

      final body = response.data;
      final data = body is Map<String, dynamic> && body.containsKey('data')
          ? body['data']
          : body;

      if (data is! List) return const [];

      return data
          .whereType<Map<String, dynamic>>()
          .map(StorageNode.fromJson)
          .toList();
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) rethrow;
      throw _toApiException(error);
    }
  }

  ApiException _toApiException(DioException error) {
    final data = error.response?.data;
    ApiError apiError;
    if (data is Map<String, dynamic> && data['error'] is Map<String, dynamic>) {
      apiError = ApiError.fromJson(data['error'] as Map<String, dynamic>);
    } else {
      apiError = ApiError(
        code: 'INTERNAL_ERROR',
        message: error.message ?? 'Network request failed.',
      );
    }
    return ApiException(
      error: apiError,
      statusCode: error.response?.statusCode,
      requestPath: error.requestOptions.path,
    );
  }
}
