# State Contract: Unified Global Search

## SearchBloc

### Configuration

| Constant | Value |
| -------- | ----- |
| `debounceDuration` | 400 ms |
| `pageSize` | 20 |
| `maxRecentSearches` | 10 |
| `skeletonCount` | 6 |

### Events

```dart
sealed class SearchEvent extends Equatable

class SearchStarted extends SearchEvent
class QueryChanged extends SearchEvent {
  final String text
}
class FilterChanged extends SearchEvent {
  final SearchFilter filter
}
class SearchSubmitted extends SearchEvent
class QueryCleared extends SearchEvent
class RecentSearchTapped extends SearchEvent {
  final String query
}
class RecentSearchDeleted extends SearchEvent {
  final String query
}
class LoadMoreRequested extends SearchEvent
class RetryRequested extends SearchEvent
```

### States

```dart
sealed class SearchState extends Equatable

class SearchInitial extends SearchState {
  final List<RecentSearchEntry> recentSearches
  final String queryText
  final SearchFilter filter
}

class SearchLoading extends SearchState {
  final String queryText
  final SearchFilter filter
}

class SearchLoaded extends SearchState {
  final SearchPageData data
  final bool isLoadingMore
}

class SearchEmpty extends SearchState {
  final String queryText
  final SearchFilter filter
}

class SearchError extends SearchState {
  final String message
  final String queryText
  final SearchFilter filter
}
```

### Event → Behavior Matrix

| Event | Debounce | Network | State emit |
| ----- | -------- | ------- | ---------- |
| `SearchStarted` | — | — | Load recents → `SearchInitial` |
| `QueryChanged` | 400 ms | search if non-empty | empty → `SearchInitial`; else `SearchLoading` → result |
| `FilterChanged` | — | immediate if query set | `SearchLoading` → result |
| `SearchSubmitted` | cancel pending | immediate | `SearchLoading` → result |
| `QueryCleared` | cancel | cancel token | `SearchInitial` |
| `RecentSearchTapped` | — | immediate | set text → `SearchLoading` → result |
| `RecentSearchDeleted` | — | — | update recents in `SearchInitial` |
| `LoadMoreRequested` | — | offset+20 | `SearchLoaded(isLoadingMore: true)` → append |
| `RetryRequested` | — | retry current | `SearchLoading` → result |

### Cache Behavior

On successful fetch:
1. Store `SearchResultPage` at cache key.
2. On identical key request before TTL/session end, emit cached data without network.
3. Invalidate cache entry on explicit retry after error.

Recent search save: after successful `SearchLoaded` or `SearchEmpty` with non-empty query.

### Cancellation

- `_requestGeneration` incremented on each new search.
- Prior `CancelToken.cancel()` called.
- After async gap: emit only if `generation == _requestGeneration && !isClosed`.

### BlocSelector Targets

| Selector | Rebuild scope |
| -------- | ------------- |
| `state.queryText` + filter | Header field + chips only |
| Results list slice | `SearchResultsList` only |
| `recentSearches` | `SearchRecentSection` only |
| `isLoadingMore` | `SearchPaginationFooter` only |

### Lifecycle

- `SearchBloc.close()` cancels debounce timer and active `CancelToken`.
- `SearchPage` owns `TextEditingController` and `FocusNode`; disposed in `State.dispose`.
- Do not retain `BuildContext` across async gaps.

### Whitespace Rule

Trim query. If empty after trim:
- Do not call API.
- Emit `SearchInitial` with current recents.

---

## SearchRepository

### Methods

| Method | Returns |
| ------ | ------- |
| `search(query, filter, {offset, cancelToken})` | `SearchResultPage` |
| `mapToViewData(nodes)` | `List<SearchResultViewData>` |
| `resolveHierarchy(node)` | `Future<String?>` |

### Cache (repository-level)

```dart
final Map<String, SearchResultPage> _cache = {};
```

Optional clear on logout (future hook).

---

## RecentSearchStore

| Method | Behavior |
| ------ | -------- |
| `load()` | `List<RecentSearchEntry>` |
| `save(query)` | Dedupe, prepend, cap 10 |
| `delete(query)` | Remove one entry |
