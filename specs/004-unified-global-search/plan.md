# Implementation Plan: Unified Global Search

**Branch**: `004-unified-global-search` | **Date**: 2026-06-05 | **Spec**: [spec.md](./spec.md)

**Input**: Feature specification from `/specs/004-unified-global-search/spec.md` and
`/speckit.plan` design-consistency brief.

## Summary

Implement a full-screen Search experience that feels like a natural extension of
the Dashboard: same tokens, shimmer skeletons, card language, and motion curves.
Extract a shared `NodeCardBase` from existing dashboard card primitives, keep
dashboard wrappers regression-free, and build `SearchNodeCard` as an enhanced
variant with type badge, hierarchy path, relative date, tags, and metadata.

Add `SearchBloc` with 400 ms debounce, Dio request cancellation, session cache
by query+filter, local recent-search persistence (10 entries), filter chips, six
skeleton cards (no spinners), manual Load More pagination (20 per page), and
navigation to unified node details. Wire dashboard header search action to
`/search`.

## Technical Context

**Language/Version**: Dart 3.12.1 with Flutter stable.

**Primary Dependencies**: `flutter_bloc`, `go_router`, `get_it`, `equatable`,
`dio` (CancelToken), `flutter_animate`, `cached_network_image`, existing
`StorageRepository` patterns, new `SearchApi` / `SearchRepository`,
`shared_preferences` for recent searches.

**Storage**: REST `GET /search` with `q`, optional `type`, `limit`, and `offset`
for manual pagination. Recent searches persisted locally per device.

**Testing**: `flutter test` — bloc unit tests (debounce, cancel, cache, filters,
pagination, recent searches), widget tests (all UI states, cards, chips, a11y),
navigation tests. `flutter analyze` + `dart format`.

**Target Platform**: Flutter mobile first (Android/iOS), responsive tablet, web
secondary.

**Project Type**: Flutter app feature module with shared card extraction.

**Performance Goals**: Skeleton visible < 100 ms after debounce fires; only latest
query/filter updates UI; 60 FPS scroll; no request per keystroke; cache hits avoid
network; hierarchy resolution must not block initial paint (best-effort async).

**Constraints**: Dashboard visual parity (no regressions), constitution compliance,
reuse-before-create for cards/skeletons/shimmer, lifecycle-safe debounce timers and
CancelTokens, minimum 44×44 touch targets.

**Scale/Scope**: 1 page, 10+ widgets, 1 bloc, 1 repository, shared card
foundation refactor, route + DI wiring, ~35 tests.

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
| --------- | ------ | ----- |
| Flutter Style | PASS | Extract shared widgets; files < 200 lines target; two-space format |
| Testable Design | PASS | SearchBloc + repository injectable; timers/CancelToken mockable |
| Testing Standards | PASS | Unit + widget + navigation + a11y tests defined per user story |
| UX Consistency | PASS | Design tokens, dashboard shimmer/cards/motion, empty/error states |
| Performance/Lifecycle | PASS | Debounce, cancel, cache, dispose timers, emit guards documented |

**Post-design re-check**: PASS — shared card extraction justified in Complexity
Tracking; no other exceptions.

## Complexity Tracking

| Violation | Why Needed | Simpler Alternative Rejected Because |
| --------- | ---------- | ------------------------------------ |
| Extract `NodeCardBase` from dashboard cards | Search + future screens need identical card DNA without duplicating thumbnail, tag, press, and skeleton logic | Leaving cards dashboard-only forces a parallel Search card implementation that diverges visually within one release |
| New `search` feature module | Search has distinct bloc, API, persistence, and page lifecycle separate from dashboard inline search remnants | Extending `DashboardBloc` couples unrelated state and prevents dedicated cancel/cache/pagination behavior |

## Project Structure

### Documentation (this feature)

```text
specs/004-unified-global-search/
├── plan.md
├── research.md
├── data-model.md
├── quickstart.md
├── contracts/
│   ├── api-contract.md
│   ├── ui-contract.md
│   ├── navigation-contract.md
│   └── state-contract.md
└── tasks.md                    # Phase 2 — /speckit-tasks
```

### Source Code (repository root)

```text
lib/
├── shared/widgets/node_cards/           # NEW — shared card foundation
│   ├── node_card_base.dart              # container, press, thumbnail, tags
│   ├── node_card_thumbnail.dart
│   ├── node_card_tags.dart
│   ├── node_type_badge.dart
│   ├── node_hierarchy_path.dart
│   └── node_card_tap_scale.dart         # reuse DashboardAnimationSpecs tap scale
│
├── features/
│   ├── dashboard/                       # MODIFY — thin wrappers only
│   │   └── presentation/widgets/
│   │       ├── dashboard_preview_thumbnail_card.dart  # delegates to NodeCardBase
│   │       ├── dashboard_recent_row.dart              # delegates to NodeCardBase row layout
│   │       ├── dashboard_space_card.dart              # unchanged public API
│   │       ├── dashboard_container_card.dart
│   │       ├── dashboard_item_card.dart
│   │       ├── dashboard_header.dart                  # wire onSearchTap → /search
│   │       └── loading/                               # skeletons delegate to shared sizes
│   │
│   ├── search/                          # NEW
│   │   ├── data/
│   │   │   ├── search_api.dart
│   │   │   ├── search_repository_impl.dart
│   │   │   ├── recent_search_store.dart
│   │   │   └── search_hierarchy_resolver.dart
│   │   ├── domain/
│   │   │   ├── search_repository.dart
│   │   │   └── entities/
│   │   │       ├── search_filter.dart
│   │   │       ├── search_result_page.dart
│   │   │       ├── search_result_view_data.dart
│   │   │       └── recent_search_entry.dart
│   │   └── presentation/
│   │       ├── bloc/
│   │       │   └── search_bloc.dart
│   │       ├── pages/
│   │       │   └── search_page.dart
│   │       └── widgets/
│   │           ├── search_header.dart
│   │           ├── search_field.dart
│   │           ├── search_filter_chips.dart
│   │           ├── search_node_card.dart
│   │           ├── search_results_list.dart
│   │           ├── search_pagination_footer.dart
│   │           ├── search_recent_section.dart
│   │           ├── search_initial_empty_view.dart
│   │           ├── search_no_results_view.dart
│   │           ├── search_error_view.dart
│   │           ├── search_animation_specs.dart
│   │           └── loading/
│   │               ├── search_card_skeleton.dart
│   │               └── search_results_skeleton.dart
│   │
│   ├── node_details/                    # REUSE — NodeBreadcrumbResolver patterns
│   └── storage/                         # EXISTING — StorageNode entity reused
│
├── core/
│   ├── di/service_locator.dart          # register search deps
│   └── routing/app_router.dart          # /search route

test/features/search/
├── bloc/search_bloc_test.dart
├── data/search_repository_impl_test.dart
├── data/recent_search_store_test.dart
├── pages/search_page_test.dart
├── pages/search_navigation_test.dart
└── widgets/
    ├── search_node_card_test.dart
    ├── search_filter_chips_test.dart
    ├── search_recent_section_test.dart
    └── search_states_test.dart

test/shared/widgets/node_cards/
└── node_card_base_test.dart
```

**Structure Decision**: Single Flutter app. Shared card foundation lives under
`lib/shared/widgets/node_cards/` so Dashboard, Search, and future favorites/recent
screens consume the same primitives. Search feature is isolated under
`lib/features/search/` following existing `dashboard` and `node_details` patterns.

## Component Reuse Strategy

### Reuse directly (no visual change)

| Asset | Location | Search usage |
| ----- | -------- | -------------- |
| Design tokens | `.specify/design-token.json` | All spacing, radius, colors, chip metrics |
| `DashboardShimmer` | `dashboard/.../dashboard_shimmer.dart` | Wrap `SearchCardSkeleton` |
| `DashboardSkeletonBox` | `dashboard/.../dashboard_skeleton_box.dart` | Placeholder bars in search skeleton |
| `DashboardAnimationSpecs` | `dashboard_animation_specs.dart` | Tap scale, stagger, 250 ms transitions |
| `DashboardResponsiveContainer` | `dashboard_responsive_container.dart` | Max-width content on tablet/desktop |
| `AppBackgroundPattern` | `shared/widgets/app_background_pattern.dart` | Optional subtle background parity |
| `StorageNode` | `storage/domain/entities/storage_node.dart` | Parse search API nodes |
| `NodeBreadcrumbResolver` | `node_details/data/...` | Adapt for per-result hierarchy (best-effort) |
| `EmptyState` | `shared/widgets/empty_state.dart` | Pattern for no-results / error copy |

### Extract then reuse (Phase 1 refactor)

| New shared | Extracted from | Consumers |
| ---------- | -------------- | --------- |
| `NodeCardBase` | `DashboardPreviewThumbnailCard` + `DashboardRecentRow` shared internals | Dashboard wrappers, `SearchNodeCard`, skeletons |
| `NodeCardThumbnail` | `_CardImage` / row thumbnail | All node cards |
| `NodeCardTags` | Future tag row (node details chips pattern) | Search cards |
| `NodeTypeBadge` | Node details type badge styling | Search cards |

### Dashboard wrappers (regression-safe)

- `DashboardPreviewThumbnailCard` — keeps public constructor/API; delegates layout to `NodeCardBase` vertical variant.
- `DashboardRecentRow` — keeps public API; delegates to `NodeCardBase` horizontal row variant.
- Existing dashboard widget tests MUST pass unchanged after extraction.

### Search-only widgets

- `SearchPage`, `SearchHeader`, `SearchField`, `SearchFilterChips`, `SearchNodeCard`,
  `SearchResultsList`, `SearchRecentSection`, state views, `SearchCardSkeleton`,
  `SearchPaginationFooter`.

## Phase Breakdown

### Phase 0 — Research (complete → `research.md`)

Resolve: debounce/cancel pattern, pagination param, recent-search store,
hierarchy resolution strategy, card extraction approach, animation constants.

### Phase 1 — Design artifacts (this command)

- `data-model.md` — entities and bloc state shapes
- `contracts/` — API, UI, navigation, state
- `quickstart.md` — setup and verification commands

### Phase 2 — Tasks (`/speckit-tasks`, not this command)

Ordered implementation tasks for card extraction → data layer → bloc → UI →
dashboard wiring → tests.

## Implementation Phases (high level)

### Phase A — Shared card foundation (no dashboard visual change)

1. Create `NodeCardBase` with vertical + horizontal layout modes.
2. Refactor `DashboardPreviewThumbnailCard` and `DashboardRecentRow` to delegate.
3. Run existing dashboard + node_details card widget tests — zero visual regression.

### Phase B — Search data layer

1. Add `SearchApi.search()` with CancelToken support.
2. Add `SearchRepository` + `SearchResultPage` mapping (`hasMore` from response
   length vs limit).
3. Add `RecentSearchStore` via `shared_preferences`.
4. Add `SearchHierarchyResolver` — lightweight path labels from `spaceId` /
   `parentId` with cached name lookups; degrade to partial path on failure.

### Phase C — SearchBloc

Events: `SearchOpened`, `QueryChanged`, `FilterChanged`, `Submitted`, `Cleared`,
`RecentTapped`, `RecentDeleted`, `LoadMore`, `Retry`.

States: `SearchInitial`, `SearchLoading`, `SearchLoaded`, `SearchLoadingMore`,
`SearchEmpty`, `SearchError`.

Behaviors: 400 ms debounce, generation counter + CancelToken, cache key
`"$query|$filter|$offset"`, persist recent on successful non-empty query.

### Phase D — Search UI

1. `SearchPage` with `CustomScrollView` / `ListView` + `AnimatedSwitcher` content.
2. Header: back, filled `SearchField`, clear button.
3. Filter chips row.
4. Content states per UI contract.
5. `SearchNodeCard` staggered fade+slide (250 ms, 30 ms stagger).
6. Wire dashboard `onSearchTap` → `context.push('/search')`.

### Phase E — Tests & polish

Bloc tests with `bloc_test` + fake async; widget tests per state; navigation tests;
a11y semantics; `flutter analyze`.

## Animation Plan

| Moment | Technique | Timing |
| ------ | --------- | ------ |
| Page entry | `flutter_animate` stagger: header → field → chips → empty | 250 ms total, 40 ms stagger |
| Results appear | Fade + `translateY(8)` per card | 250 ms, 30 ms stagger |
| Query/filter change | `AnimatedSwitcher` cross-fade on results container | 250 ms |
| Chip active state | `AnimatedContainer` border/fill | 200 ms, easeOut |
| Tap card | Scale 0.97 | 150 ms (`DashboardAnimationSpecs.tapScale`) |

Reuse `DashboardAnimationSpecs` constants; add `SearchAnimationSpecs` only for
search-specific stagger offsets if needed.

## Performance Plan

| Concern | Mitigation |
| ------- | ---------- |
| Keystroke floods | 400 ms debounce; ignore whitespace-only queries |
| Stale results | `CancelToken` + request generation counter |
| Repeat queries | In-memory cache in `SearchRepository` or bloc layer |
| Hierarchy N+1 | Resolve paths lazily per visible card batch; cache segment names session-wide |
| Rebuild scope | `BlocSelector` on results list, chips, recent section |
| List perf | `ListView.builder` for results; skeleton uses fixed 6 children |
| Lifecycle | Dispose `TextEditingController`, `FocusNode`, debounce timer on bloc close |

## Future-Proofing

`SearchNodeCard` / `NodeCardBase` reserve optional metadata row slot below hierarchy
for future: suggestions, saved searches, advanced filters, multi-select, analytics
badges — without changing core thumbnail/title/description/tags layout.

## Risks & Mitigations

| Risk | Mitigation |
| ---- | ---------- |
| Dashboard card regression | Extract-only refactor with existing widget tests first |
| Slow hierarchy resolution | Best-effort async; show title immediately, path fades in |
| API lacks offset pagination | Document in api-contract; fallback `limit` increase behind Load More |
| Recent search privacy on shared device | Local only; cleared on logout (hook in AuthBloc later) |
