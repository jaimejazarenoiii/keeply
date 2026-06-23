# Data Model: Unified Global Search

## Scope

Defines search-specific entities, view models, and bloc state shapes. Reuses
existing `StorageNode`, `NodeImage`, and `NodeType` from
`lib/features/storage/domain/entities/storage_node.dart`. Does not duplicate node
domain models.

## Domain Entities (Existing — Reused)

### StorageNode

Search API returns the same node shape:

- `id`, `type`, `name`, `parentId`, `spaceId`
- `images`, `metadata`, `tags`, `description`, `quantity`
- `createdAt`, `updatedAt`

## Search Domain Entities

### SearchFilter

| Value | API `type` param |
| ----- | ---------------- |
| `all` | omitted |
| `spaces` | `SPACE` |
| `containers` | `CONTAINER` |
| `items` | `ITEM` |

### SearchQuery

| Field | Type | Rules |
| ----- | ---- | ----- |
| `text` | `String` | Trimmed; empty → no search request |
| `filter` | `SearchFilter` | Default `all` |

Cache key: `"${text.toLowerCase()}|${filter.name}|$offset"`

### SearchResultPage

| Field | Type | Notes |
| ----- | ---- | ----- |
| `results` | `List<StorageNode>` | Current page nodes |
| `offset` | `int` | Starting index of this page |
| `limit` | `int` | Default 20 |
| `hasMore` | `bool` | `results.length == limit` |

### RecentSearchEntry

| Field | Type | Rules |
| ----- | ---- | ----- |
| `query` | `String` | Trimmed, non-empty |
| `searchedAt` | `DateTime` | ISO-8601 in persistence |

Store max 10 unique queries; most recent first; dedupe moves existing entry to top.

## View Models

### SearchResultViewData

UI-ready row for `SearchNodeCard`.

| Field | Type | Source |
| ----- | ---- | ------ |
| `node` | `StorageNode` | API result |
| `typeLabel` | `String` | Space / Container / Item |
| `typeIcon` | `IconData` | grid / box / package |
| `thumbnailUrl` | `String?` | First image by `sortOrder` |
| `title` | `String` | `node.name` |
| `description` | `String?` | `node.description`, max 2 lines in UI |
| `tags` | `List<String>` | Up to 3 visible + overflow count |
| `hierarchyPath` | `String?` | e.g. `Home > Office > Drawer` |
| `relativeUpdated` | `String?` | "2d ago" from `updatedAt` |
| `quantity` | `int?` | Items only, hidden if null/0 |
| `metadataLine` | `String?` | Container parent context or space meta |

Factory: `SearchResultViewData.fromNode(StorageNode, {hierarchyPath})`

### SearchPageData

Aggregate for loaded state.

| Field | Type | Notes |
| ----- | ---- | ----- |
| `query` | `String` | Active query text |
| `filter` | `SearchFilter` | Active chip |
| `results` | `List<SearchResultViewData>` | Accumulated across Load More |
| `hasMore` | `bool` | Show pagination footer |
| `isLoadingMore` | `bool` | Footer loading state |

## Bloc State Model

### SearchState (sealed)

```dart
sealed class SearchState extends Equatable

class SearchInitial extends SearchState {
  final List<RecentSearchEntry> recentSearches
  final String queryText        // field value (may be empty)
  final SearchFilter filter
}

class SearchLoading extends SearchState {
  final String queryText
  final SearchFilter filter
  final List<SearchResultViewData>? previousResults  // for AnimatedSwitcher
}

class SearchLoaded extends SearchState {
  final SearchPageData data
}

class SearchEmpty extends SearchState {
  final String queryText
  final SearchFilter filter
}

class SearchError extends SearchState {
  final String message
  final String queryText
  final SearchFilter filter
  final List<SearchResultViewData>? previousResults
}
```

### SearchEvent (sealed)

| Event | Payload | Behavior |
| ----- | ------- | -------- |
| `SearchStarted` | — | Load recent searches; autofocus handled in widget |
| `QueryChanged` | `text` | Update field; schedule debounced search |
| `FilterChanged` | `SearchFilter` | Re-run search if query non-empty |
| `SearchSubmitted` | — | Immediate search (bypass debounce wait) |
| `QueryCleared` | — | Reset to `SearchInitial` |
| `RecentSearchTapped` | `query` | Set field + search |
| `RecentSearchDeleted` | `query` | Remove from store |
| `LoadMoreRequested` | — | Fetch next offset, append |
| `RetryRequested` | — | Re-run current query+filter |

## Persistence Schema

**Key**: `recent_searches_v1`

**Value**: JSON array

```json
[
  { "query": "office", "searchedAt": "2026-06-05T12:00:00.000Z" }
]
```

## API Request/Response Mapping

**Request**: `GET /search?q={text}&type={SPACE|CONTAINER|ITEM}&limit=20&offset={n}`

**Response envelope**: `{ "data": [ StorageNode, ... ] }`

**Mapping**:
- `data` → `List<StorageNode>`
- `hasMore` derived client-side from `data.length == limit`

## Hierarchy Resolution Cache

Session map: `Map<String, String>` keyed by `"${type}:${id}"` → display name.

Resolver output per node id: optional path string cached after first resolve.

## Validation Rules

| Rule | Enforcement |
| ---- | ----------- |
| Query whitespace-only | No API call; stay in `SearchInitial` |
| Query length | No hard min; backend handles empty results |
| Recent save | Only after completed search with `query.length >= 1` |
| Load More | No-op if `!hasMore` or already `isLoadingMore` |
| Filter change during load | Cancel prior; latest filter wins |

## State Transitions

```text
SearchInitial
  └─(debounced query)─→ SearchLoading ─→ SearchLoaded | SearchEmpty | SearchError

SearchLoaded
  └─(LoadMore)─→ SearchLoaded (isLoadingMore=true) ─→ append results

SearchLoaded | SearchEmpty | SearchError
  └─(QueryCleared)─→ SearchInitial

SearchError
  └─(Retry)─→ SearchLoading
```
