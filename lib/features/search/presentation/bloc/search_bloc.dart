import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:keeply/features/search/data/recent_search_store.dart';
import 'package:keeply/features/search/domain/entities/recent_search_entry.dart';
import 'package:keeply/features/search/domain/entities/search_filter.dart';
import 'package:keeply/features/search/domain/entities/search_result_view_data.dart';
import 'package:keeply/features/search/domain/search_repository.dart';
import 'package:keeply/features/storage/domain/entities/storage_node.dart';

class SearchPageData extends Equatable {
  const SearchPageData({
    required this.query,
    required this.filter,
    required this.results,
    required this.hasMore,
  });

  final String query;
  final SearchFilter filter;
  final List<SearchResultViewData> results;
  final bool hasMore;

  @override
  List<Object?> get props => [query, filter, results, hasMore];
}

sealed class SearchEvent extends Equatable {
  const SearchEvent();
  @override
  List<Object?> get props => [];
}

class SearchStarted extends SearchEvent {
  const SearchStarted();
}

class QueryChanged extends SearchEvent {
  const QueryChanged(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}

class FilterChanged extends SearchEvent {
  const FilterChanged(this.filter);
  final SearchFilter filter;
  @override
  List<Object?> get props => [filter];
}

class SearchSubmitted extends SearchEvent {
  const SearchSubmitted();
}

class QueryCleared extends SearchEvent {
  const QueryCleared();
}

class RecentSearchTapped extends SearchEvent {
  const RecentSearchTapped(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class RecentSearchDeleted extends SearchEvent {
  const RecentSearchDeleted(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class LoadMoreRequested extends SearchEvent {
  const LoadMoreRequested();
}

class RetryRequested extends SearchEvent {
  const RetryRequested();
}

sealed class SearchState extends Equatable {
  const SearchState({
    required this.queryText,
    required this.filter,
    this.recentSearches = const [],
  });

  final String queryText;
  final SearchFilter filter;
  final List<RecentSearchEntry> recentSearches;

  @override
  List<Object?> get props => [queryText, filter, recentSearches];
}

class SearchInitial extends SearchState {
  const SearchInitial({
    required super.queryText,
    required super.filter,
    super.recentSearches,
  });
}

class SearchLoading extends SearchState {
  const SearchLoading({
    required super.queryText,
    required super.filter,
    super.recentSearches,
  });
}

class SearchLoaded extends SearchState {
  const SearchLoaded({
    required this.data,
    required super.queryText,
    required super.filter,
    super.recentSearches,
    this.isLoadingMore = false,
  });

  final SearchPageData data;
  final bool isLoadingMore;

  @override
  List<Object?> get props => [...super.props, data, isLoadingMore];
}

class SearchEmpty extends SearchState {
  const SearchEmpty({
    required super.queryText,
    required super.filter,
    super.recentSearches,
  });
}

class SearchError extends SearchState {
  const SearchError({
    required this.message,
    required super.queryText,
    required super.filter,
    super.recentSearches,
  });

  final String message;

  @override
  List<Object?> get props => [...super.props, message];
}

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc({
    required SearchRepository repository,
    required RecentSearchStore recentSearchStore,
  }) : _repository = repository,
       _recentSearchStore = recentSearchStore,
       super(
         const SearchInitial(
           queryText: '',
           filter: SearchFilter.all,
         ),
       ) {
    on<SearchStarted>(_onStarted);
    on<QueryChanged>(_onQueryChanged);
    on<FilterChanged>(_onFilterChanged);
    on<SearchSubmitted>(_onSubmitted);
    on<QueryCleared>(_onCleared);
    on<RecentSearchTapped>(_onRecentTapped);
    on<RecentSearchDeleted>(_onRecentDeleted);
    on<LoadMoreRequested>(_onLoadMore);
    on<RetryRequested>(_onRetry);
  }

  static const debounceDuration = Duration(milliseconds: 400);
  static const pageSize = 20;

  final SearchRepository _repository;
  final RecentSearchStore _recentSearchStore;

  Timer? _debounceTimer;
  CancelToken? _cancelToken;
  var _requestGeneration = 0;

  Future<void> _onStarted(SearchStarted event, Emitter<SearchState> emit) async {
    final recents = _recentSearchStore.load();
    emit(
      SearchInitial(
        queryText: state.queryText,
        filter: state.filter,
        recentSearches: recents,
      ),
    );
  }

  Future<void> _onQueryChanged(
    QueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final text = event.text;
    final filter = state.filter;
    final recents = state.recentSearches;

    _debounceTimer?.cancel();

    if (text.trim().isEmpty) {
      _cancelActiveRequest();
      emit(SearchInitial(queryText: text, filter: filter, recentSearches: recents));
      return;
    }

    emit(SearchLoading(queryText: text, filter: filter, recentSearches: recents));

    _debounceTimer = Timer(debounceDuration, () {
      add(const SearchSubmitted());
    });
  }

  Future<void> _onFilterChanged(
    FilterChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = state.queryText;
    if (query.trim().isEmpty) {
      emit(
        SearchInitial(
          queryText: query,
          filter: event.filter,
          recentSearches: state.recentSearches,
        ),
      );
      return;
    }
    await _runSearch(
      emit,
      query: query,
      filter: event.filter,
      offset: 0,
    );
  }

  Future<void> _onSubmitted(
    SearchSubmitted event,
    Emitter<SearchState> emit,
  ) async {
    _debounceTimer?.cancel();
    final query = state.queryText;
    if (query.trim().isEmpty) return;
    await _runSearch(
      emit,
      query: query,
      filter: state.filter,
      offset: 0,
    );
  }

  Future<void> _onCleared(QueryCleared event, Emitter<SearchState> emit) async {
    _debounceTimer?.cancel();
    _cancelActiveRequest();
    emit(
      SearchInitial(
        queryText: '',
        filter: state.filter,
        recentSearches: state.recentSearches,
      ),
    );
  }

  Future<void> _onRecentTapped(
    RecentSearchTapped event,
    Emitter<SearchState> emit,
  ) async {
    await _runSearch(
      emit,
      query: event.query,
      filter: state.filter,
      offset: 0,
      updateQueryText: true,
    );
  }

  Future<void> _onRecentDeleted(
    RecentSearchDeleted event,
    Emitter<SearchState> emit,
  ) async {
    final recents = await _recentSearchStore.delete(event.query);
    emit(_copyStateWithRecents(state, recents));
  }

  Future<void> _onLoadMore(
    LoadMoreRequested event,
    Emitter<SearchState> emit,
  ) async {
    final current = state;
    if (current is! SearchLoaded || current.isLoadingMore || !current.data.hasMore) {
      return;
    }

    emit(
      SearchLoaded(
        data: current.data,
        queryText: current.queryText,
        filter: current.filter,
        recentSearches: current.recentSearches,
        isLoadingMore: true,
      ),
    );

    final generation = ++_requestGeneration;
    final nextOffset = current.data.results.length;

    try {
      final page = await _repository.search(
        query: current.data.query,
        filter: current.data.filter,
        limit: pageSize,
        offset: nextOffset,
      );
      if (isClosed || generation != _requestGeneration) return;

      final newNodes = page.results;
      final mapped = await _mapResults(newNodes);
      if (isClosed || generation != _requestGeneration) return;

      final combined = [...current.data.results, ...mapped];
      emit(
        SearchLoaded(
          data: SearchPageData(
            query: current.data.query,
            filter: current.data.filter,
            results: combined,
            hasMore: page.hasMore,
          ),
          queryText: current.queryText,
          filter: current.filter,
          recentSearches: current.recentSearches,
        ),
      );
    } on Object {
      if (isClosed || generation != _requestGeneration) return;
      emit(
        SearchLoaded(
          data: current.data,
          queryText: current.queryText,
          filter: current.filter,
          recentSearches: current.recentSearches,
        ),
      );
    }
  }

  Future<void> _onRetry(RetryRequested event, Emitter<SearchState> emit) async {
    await _runSearch(
      emit,
      query: state.queryText,
      filter: state.filter,
      offset: 0,
    );
  }

  Future<void> _runSearch(
    Emitter<SearchState> emit, {
    required String query,
    required SearchFilter filter,
    required int offset,
    bool updateQueryText = false,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      emit(
        SearchInitial(
          queryText: updateQueryText ? '' : state.queryText,
          filter: filter,
          recentSearches: state.recentSearches,
        ),
      );
      return;
    }

    _cancelActiveRequest();
    final generation = ++_requestGeneration;
    _cancelToken = CancelToken();

    emit(
      SearchLoading(
        queryText: updateQueryText ? trimmed : state.queryText,
        filter: filter,
        recentSearches: state.recentSearches,
      ),
    );

    try {
      final page = await _repository.search(
        query: trimmed,
        filter: filter,
        limit: pageSize,
        offset: offset,
        cancelToken: _cancelToken,
      );
      if (isClosed || generation != _requestGeneration) return;

      final mapped = await _mapResults(page.results);
      if (isClosed || generation != _requestGeneration) return;

      final recents = await _recentSearchStore.save(trimmed);

      if (mapped.isEmpty) {
        emit(
          SearchEmpty(
            queryText: trimmed,
            filter: filter,
            recentSearches: recents,
          ),
        );
        return;
      }

      emit(
        SearchLoaded(
          data: SearchPageData(
            query: trimmed,
            filter: filter,
            results: mapped,
            hasMore: page.hasMore,
          ),
          queryText: trimmed,
          filter: filter,
          recentSearches: recents,
        ),
      );
    } on DioException catch (error) {
      if (CancelToken.isCancel(error)) return;
      if (isClosed || generation != _requestGeneration) return;
      emit(
        SearchError(
          message: 'Unable to search right now. Please try again.',
          queryText: trimmed,
          filter: filter,
          recentSearches: state.recentSearches,
        ),
      );
    } on Object {
      if (isClosed || generation != _requestGeneration) return;
      emit(
        SearchError(
          message: 'Unable to search right now. Please try again.',
          queryText: trimmed,
          filter: filter,
          recentSearches: state.recentSearches,
        ),
      );
    }
  }

  Future<List<SearchResultViewData>> _mapResults(
    List<StorageNode> nodes,
  ) async {
    final results = <SearchResultViewData>[];
    for (final node in nodes) {
      final path = await _repository.resolveHierarchyPath(node);
      results.add(_repository.mapToViewData(node, hierarchyPath: path));
    }
    return results;
  }

  SearchState _copyStateWithRecents(
    SearchState current,
    List<RecentSearchEntry> recents,
  ) => switch (current) {
    SearchInitial() => SearchInitial(
      queryText: current.queryText,
      filter: current.filter,
      recentSearches: recents,
    ),
    SearchLoading() => SearchLoading(
      queryText: current.queryText,
      filter: current.filter,
      recentSearches: recents,
    ),
    SearchLoaded() => SearchLoaded(
      data: current.data,
      queryText: current.queryText,
      filter: current.filter,
      recentSearches: recents,
      isLoadingMore: current.isLoadingMore,
    ),
    SearchEmpty() => SearchEmpty(
      queryText: current.queryText,
      filter: current.filter,
      recentSearches: recents,
    ),
    SearchError() => SearchError(
      message: current.message,
      queryText: current.queryText,
      filter: current.filter,
      recentSearches: recents,
    ),
  };

  void _cancelActiveRequest() {
    _cancelToken?.cancel();
    _cancelToken = null;
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    _cancelActiveRequest();
    return super.close();
  }
}
