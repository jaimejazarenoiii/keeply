# Navigation Contract: Unified Global Search

## Routes

### Search

| Path | Page | Notes |
| ---- | ---- | ----- |
| `/search` | `SearchPage` | Full-screen search; push from dashboard |

Optional future deep link:
- `/search?q=office` — prefill query (phase 2)

### Entry Points

| Source | Action | Navigation |
| ------ | ------ | ---------- |
| Dashboard header search button | Tap | `context.push('/search')` |
| Keyboard search action on dashboard | N/A | Dashboard opens search page (same push) |

Update `DashboardHeader.onSearchTap` and `DashboardPage` to navigate.

### Result → Node Details

| Result type | Route |
| ----------- | ----- |
| Space | `/spaces/:id` |
| Container | `/containers/:id` |
| Item | `/items/:id` |

Use `context.push()` for drill-down. Pop returns to Search with field state
preserved via bloc instance scoped to route (factory registration).

### Back Navigation

| From | Action | Result |
| ---- | ------ | ------ |
| SearchPage header back | `context.pop()` | Return to Dashboard |
| System back | Pop | Same |

Cancel in-flight search on pop via bloc `close()` disposing timers/tokens.

## Transition Guidelines

- Page push: standard platform transition (Material / Cupertino per theme).
- Result tap: optional `Hero` on thumbnail tag `search-thumb-{id}`; fallback fade.
- Do not use nested navigators.

## Service Locator

```dart
..registerLazySingleton<SearchApi>(() => SearchApi(sl<ApiClient>()))
..registerLazySingleton<SearchRepository>(
  () => SearchRepositoryImpl(
    api: sl<SearchApi>(),
    hierarchyResolver: sl<SearchHierarchyResolver>(),
  ),
)
..registerLazySingleton<RecentSearchStore>(() => RecentSearchStore(...))
..registerFactory<SearchBloc>(
  () => SearchBloc(
    repository: sl<SearchRepository>(),
    recentSearchStore: sl<RecentSearchStore>(),
  ),
)
```

`SearchBloc` as factory — new instance per `SearchPage` visit.

## Router Snippet (expected)

```dart
GoRoute(
  path: '/search',
  builder: (context, state) => BlocProvider(
    create: (_) => sl<SearchBloc>()..add(const SearchStarted()),
    child: const SearchPage(),
  ),
),
```
