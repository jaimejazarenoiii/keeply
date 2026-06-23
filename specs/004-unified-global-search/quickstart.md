# Quickstart: Unified Global Search

## Prerequisites

- Branch `004-unified-global-search` checked out
- Authenticated app shell running
- Backend `GET /search` endpoint available
- Dashboard redesign complete (visual reference)
- Unified node details routes active
- Design sources:
  - `.specify/design-token.json`
  - `.specify/assets/design-system-v1.jpeg`

## Dependencies

```bash
flutter pub add shared_preferences
```

Already in project: `flutter_animate`, `cached_network_image`, `dio`, `flutter_bloc`.

## Key Files to Create

```text
lib/shared/widgets/node_cards/
lib/features/search/data/
lib/features/search/domain/
lib/features/search/presentation/
test/features/search/
```

## Service Locator (expected)

```dart
..registerLazySingleton<SearchApi>(() => SearchApi(sl<ApiClient>()))
..registerLazySingleton<SearchHierarchyResolver>(
  () => SearchHierarchyResolver(sl<StorageRepository>()),
)
..registerLazySingleton<SearchRepository>(
  () => SearchRepositoryImpl(
    api: sl<SearchApi>(),
    hierarchyResolver: sl<SearchHierarchyResolver>(),
  ),
)
..registerLazySingleton<RecentSearchStore>(
  () => RecentSearchStore(sl<SharedPreferences>()),
)
..registerFactory<SearchBloc>(
  () => SearchBloc(
    repository: sl<SearchRepository>(),
    recentSearchStore: sl<RecentSearchStore>(),
  ),
)
```

Initialize `SharedPreferences` in `setupServiceLocator()` before store registration.

## Router Addition

```dart
GoRoute(
  path: '/search',
  builder: (context, state) => BlocProvider(
    create: (_) => sl<SearchBloc>()..add(const SearchStarted()),
    child: const SearchPage(),
  ),
),
```

## Dashboard Wiring

```dart
// dashboard_page.dart
DashboardHeader(
  onSearchTap: () => context.push('/search'),
),
```

## Verification Commands

```bash
dart format .
flutter analyze
flutter test test/features/search/
flutter test test/features/dashboard/presentation/widgets/
flutter test test/shared/widgets/node_cards/
```

## Manual Test Checklist

1. Tap dashboard search → full-screen Search opens with keyboard focused.
2. Type query → wait 400 ms → six skeletons appear → results fade in.
3. Type quickly → only final query results shown.
4. Switch filter chips → results update smoothly.
5. Tap result → correct node details page opens.
6. Clear field → initial empty state + recent searches.
7. Tap recent search → query restored and results load.
8. Delete recent entry → removed from list.
9. Query with 20+ matches → Load More appends cards.
10. No matches → "No results found" state.

## Implementation Order

1. `NodeCardBase` extraction + dashboard regression tests
2. `SearchApi` + `SearchRepository` + models
3. `RecentSearchStore`
4. `SearchBloc` + unit tests
5. `SearchPage` UI states + widget tests
6. Dashboard navigation wiring
7. Full test suite + analyze

## Next Command

```text
/speckit-tasks
```
