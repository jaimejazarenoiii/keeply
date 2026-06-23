# Tasks: Unified Global Search

**Input**: Design documents from `/specs/004-unified-global-search/`

**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/, quickstart.md

**Tests**: Test tasks are REQUIRED. Unit tests for bloc/repository/store; widget tests
for cards, chips, states, and page; navigation and accessibility tests for
cross-screen flows.

**Organization**: Tasks grouped by user story for independent implementation and
testing. Shared `NodeCardBase` extraction completes in Foundational phase before
search UI work.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no dependencies)
- **[Story]**: User story label (US1–US6)
- Include exact file paths in descriptions

## Path Conventions

- **Flutter app**: `lib/`, `test/`
- **Search feature**: `lib/features/search/`
- **Shared cards**: `lib/shared/widgets/node_cards/`
- **Dashboard integration**: `lib/features/dashboard/`
- **Core wiring**: `lib/core/di/service_locator.dart`, `lib/core/routing/app_router.dart`
- **Tests**: `test/features/search/`, `test/shared/widgets/node_cards/`
- **Design sources**: `.specify/design-token.json`, `.specify/assets/design-system-v1.jpeg`

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Dependencies and folder scaffolding for search and shared card work.

- [x] T001 Add `shared_preferences` dependency in `pubspec.yaml`
- [x] T002 Create `lib/features/search/` root with `data/`, `domain/`, `presentation/` subfolders
- [x] T003 [P] Create `lib/shared/widgets/node_cards/` folder for shared card foundation
- [x] T004 [P] Create `lib/features/search/presentation/widgets/loading/` folder
- [x] T005 [P] Create `test/features/search/bloc/` test folder
- [x] T006 [P] Create `test/features/search/data/` test folder
- [x] T007 [P] Create `test/features/search/pages/` and `test/features/search/widgets/` test folders
- [x] T008 [P] Create `test/shared/widgets/node_cards/` test folder

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Shared card extraction, search domain/data layer, DI, and routes.

**CRITICAL**: No user story work can begin until this phase is complete.

- [x] T009 [P] Create `NodeCardThumbnail` in `lib/shared/widgets/node_cards/node_card_thumbnail.dart`
- [x] T010 [P] Create `NodeCardTags` in `lib/shared/widgets/node_cards/node_card_tags.dart`
- [x] T011 [P] Create `NodeTypeBadge` in `lib/shared/widgets/node_cards/node_type_badge.dart`
- [x] T012 [P] Create `NodeHierarchyPath` in `lib/shared/widgets/node_cards/node_hierarchy_path.dart`
- [x] T013 [P] Create `NodeCardTapScale` press wrapper in `lib/shared/widgets/node_cards/node_card_tap_scale.dart`
- [x] T014 Implement vertical and horizontal layout modes in `lib/shared/widgets/node_cards/node_card_base.dart`
- [x] T015 Refactor `DashboardPreviewThumbnailCard` to delegate to `NodeCardBase` in `lib/features/dashboard/presentation/widgets/dashboard_preview_thumbnail_card.dart`
- [x] T016 Refactor `DashboardRecentRow` to delegate to `NodeCardBase` in `lib/features/dashboard/presentation/widgets/dashboard_recent_row.dart`
- [x] T017 [P] Widget test shared card layouts in `test/shared/widgets/node_cards/node_card_base_test.dart`
- [x] T018 [P] Re-run existing dashboard card widget tests to confirm zero visual regression in `test/features/dashboard/presentation/widgets/`
- [x] T019 [P] Create `SearchFilter` enum in `lib/features/search/domain/entities/search_filter.dart`
- [x] T020 [P] Create `SearchResultPage` entity in `lib/features/search/domain/entities/search_result_page.dart`
- [x] T021 [P] Create `SearchResultViewData` mapper entity in `lib/features/search/domain/entities/search_result_view_data.dart`
- [x] T022 [P] Create `RecentSearchEntry` entity in `lib/features/search/domain/entities/recent_search_entry.dart`
- [x] T023 Create `SearchRepository` interface in `lib/features/search/domain/search_repository.dart`
- [x] T024 Implement `SearchApi.search()` with `CancelToken`, `q`, `type`, `limit`, `offset` in `lib/features/search/data/search_api.dart`
- [x] T025 Implement session cache and `SearchResultPage` mapping in `lib/features/search/data/search_repository_impl.dart`
- [x] T026 Implement best-effort path resolution in `lib/features/search/data/search_hierarchy_resolver.dart`
- [x] T027 Implement JSON persistence capped at 10 entries in `lib/features/search/data/recent_search_store.dart`
- [x] T028 Initialize `SharedPreferences` and register search dependencies in `lib/core/di/service_locator.dart`
- [x] T029 Add `/search` route with `SearchBloc` provider in `lib/core/routing/app_router.dart`
- [x] T030 [P] Unit test repository cache and pagination mapping in `test/features/search/data/search_repository_impl_test.dart`
- [x] T031 [P] Unit test recent search cap and dedupe in `test/features/search/data/recent_search_store_test.dart`

**Checkpoint**: Foundation ready — search page and bloc can be built on shared cards and data layer.

---

## Phase 3: User Story 1 - Open Search and Find Records (Priority: P1) MVP

**Goal**: Full-screen Search opens from dashboard, debounced unified search runs,
results display, and tapping navigates to correct node details.

**Independent Test**: Tap dashboard search, type a keyword, wait for debounced
results, tap a result, and land on the matching Space/Container/Item details page.

### Tests for User Story 1

> **NOTE: Write these tests FIRST, ensure they FAIL before implementation**

- [x] T032 [P] [US1] Unit test debounce, cancel, and latest-query wins in `test/features/search/bloc/search_bloc_test.dart`
- [x] T033 [P] [US1] Widget test autofocus, placeholder, and keyboard search action in `test/features/search/widgets/search_field_test.dart`
- [x] T034 [P] [US1] Page test loading-to-results flow in `test/features/search/pages/search_page_test.dart`
- [x] T035 [P] [US1] Navigation test dashboard → search → node details in `test/features/search/pages/search_navigation_test.dart`

### Implementation for User Story 1

- [x] T036 [US1] Implement sealed `SearchEvent` and `SearchState` in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T037 [US1] Implement 400 ms debounce, generation counter, and `CancelToken` lifecycle in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T038 [P] [US1] Implement filled autofocus `SearchField` in `lib/features/search/presentation/widgets/search_field.dart`
- [x] T039 [P] [US1] Implement back + field + clear `SearchHeader` in `lib/features/search/presentation/widgets/search_header.dart`
- [x] T040 [US1] Implement `SearchResultsList` with `ListView.builder` in `lib/features/search/presentation/widgets/search_results_list.dart`
- [x] T041 [US1] Implement `SearchPage` shell with `BlocProvider` and content area in `lib/features/search/presentation/pages/search_page.dart`
- [x] T042 [US1] Wire result tap navigation to `/spaces/:id`, `/containers/:id`, `/items/:id` in `lib/features/search/presentation/widgets/search_results_list.dart`
- [x] T043 [US1] Wire dashboard `onSearchTap` to `context.push('/search')` in `lib/features/dashboard/presentation/pages/dashboard_page.dart`

**Checkpoint**: User Story 1 MVP — search open, debounced results, navigation works.

---

## Phase 4: User Story 2 - Filter Results by Node Type (Priority: P1)

**Goal**: Horizontal filter chips narrow results to All, Spaces, Containers, or Items
without retyping the query.

**Independent Test**: Run one mixed query; switch chips and verify only the expected
node types appear with smooth content transitions.

### Tests for User Story 2

- [x] T044 [P] [US2] Unit test filter changes re-query with correct API `type` in `test/features/search/bloc/search_bloc_test.dart`
- [x] T045 [P] [US2] Widget test chip selection and horizontal scroll in `test/features/search/widgets/search_filter_chips_test.dart`

### Implementation for User Story 2

- [x] T046 [P] [US2] Implement token-styled `SearchFilterChips` in `lib/features/search/presentation/widgets/search_filter_chips.dart`
- [x] T047 [US2] Handle `FilterChanged` event and cache key per filter in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T048 [US2] Mount filter chips below header with 200 ms active animation in `lib/features/search/presentation/pages/search_page.dart`

**Checkpoint**: User Stories 1 and 2 — search plus type filtering independently testable.

---

## Phase 5: User Story 3 - Understand Results at a Glance (Priority: P1)

**Goal**: Rich `SearchNodeCard` shows type badge, date, thumbnail, title, description,
tags, hierarchy path, and item quantity using dashboard visual language.

**Independent Test**: Load mixed results with/without images, tags, and hierarchy;
verify card content, truncation, and placeholder icons per node type.

### Tests for User Story 3

- [x] T049 [P] [US3] Widget test badge, date, tags `+N`, and hierarchy in `test/features/search/widgets/search_node_card_test.dart`
- [x] T050 [P] [US3] Unit test `SearchResultViewData.fromNode` mapping in `test/features/search/data/search_result_view_data_test.dart`

### Implementation for User Story 3

- [x] T051 [US3] Implement `SearchResultViewData.fromNode` with relative date and tag overflow in `lib/features/search/domain/entities/search_result_view_data.dart`
- [x] T052 [P] [US3] Implement `SearchNodeCard` extending `NodeCardBase` in `lib/features/search/presentation/widgets/search_node_card.dart`
- [x] T053 [US3] Integrate async hierarchy resolution per card in `lib/features/search/presentation/widgets/search_node_card.dart`
- [x] T054 [US3] Replace basic result rows with `SearchNodeCard` in `lib/features/search/presentation/widgets/search_results_list.dart`
- [x] T055 [US3] Add optional `Hero` tag `search-thumb-{id}` on thumbnails in `lib/features/search/presentation/widgets/search_node_card.dart`

**Checkpoint**: Result cards match Keeply node identity and hierarchy expectations.

---

## Phase 6: User Story 4 - Empty, Loading, and No-Match States (Priority: P2)

**Goal**: Initial empty, six-card shimmer skeleton, no-results, error retry, and
`AnimatedSwitcher` transitions — never a blocking spinner.

**Independent Test**: Open search without typing, run slow query, run zero-match
query; verify correct state widget and smooth cross-fades between states.

### Tests for User Story 4

- [x] T056 [P] [US4] Widget test initial empty copy and illustration in `test/features/search/widgets/search_states_test.dart`
- [x] T057 [P] [US4] Widget test six skeleton cards without spinner in `test/features/search/widgets/search_states_test.dart`
- [x] T058 [P] [US4] Widget test no-results and error retry in `test/features/search/widgets/search_states_test.dart`

### Implementation for User Story 4

- [x] T059 [P] [US4] Create `SearchCardSkeleton` using `DashboardShimmer` in `lib/features/search/presentation/widgets/loading/search_card_skeleton.dart`
- [x] T060 [P] [US4] Create six-card `SearchResultsSkeleton` in `lib/features/search/presentation/widgets/loading/search_results_skeleton.dart`
- [x] T061 [P] [US4] Create `SearchInitialEmptyView` in `lib/features/search/presentation/widgets/search_initial_empty_view.dart`
- [x] T062 [P] [US4] Create `SearchNoResultsView` in `lib/features/search/presentation/widgets/search_no_results_view.dart`
- [x] T063 [P] [US4] Create recoverable `SearchErrorView` in `lib/features/search/presentation/widgets/search_error_view.dart`
- [x] T064 [US4] Add `SearchAnimationSpecs` stagger constants in `lib/features/search/presentation/widgets/search_animation_specs.dart`
- [x] T065 [US4] Wire `AnimatedSwitcher` and state-specific content in `lib/features/search/presentation/pages/search_page.dart`
- [x] T066 [US4] Add 250 ms staggered fade+slide on result cards in `lib/features/search/presentation/widgets/search_results_list.dart`

**Checkpoint**: All search feedback states polished and transition-smooth.

---

## Phase 7: User Story 5 - Reuse Recent Searches (Priority: P2)

**Goal**: Up to ten recent queries persist locally; tap to re-run; delete individual
entries from initial empty state.

**Independent Test**: Complete searches, reopen search, tap recent query, delete one
entry; verify persistence across app restarts.

### Tests for User Story 5

- [x] T067 [P] [US5] Unit test save, dedupe, tap, and delete events in `test/features/search/bloc/search_bloc_test.dart`
- [x] T068 [P] [US5] Widget test recent list tap and delete targets in `test/features/search/widgets/search_recent_section_test.dart`

### Implementation for User Story 5

- [x] T069 [P] [US5] Implement `SearchRecentSection` in `lib/features/search/presentation/widgets/search_recent_section.dart`
- [x] T070 [US5] Load recents on `SearchStarted` and persist after completed search in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T071 [US5] Handle `RecentSearchTapped` and `RecentSearchDeleted` events in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T072 [US5] Mount recent section inside `SearchInitialEmptyView` in `lib/features/search/presentation/widgets/search_initial_empty_view.dart`

**Checkpoint**: Recent searches usable and persistent across sessions.

---

## Phase 8: User Story 6 - Load Additional Results Manually (Priority: P3)

**Goal**: First page shows 20 results; manual Load More appends next page; no
infinite scroll.

**Independent Test**: Query with 20+ matches; verify Load More appears, appends cards,
and hides when exhausted.

### Tests for User Story 6

- [x] T073 [P] [US6] Unit test `LoadMoreRequested` offset increment and append in `test/features/search/bloc/search_bloc_test.dart`
- [x] T074 [P] [US6] Widget test Load More visibility and loading-more state in `test/features/search/widgets/search_pagination_footer_test.dart`

### Implementation for User Story 6

- [x] T075 [P] [US6] Implement `SearchPaginationFooter` in `lib/features/search/presentation/widgets/search_pagination_footer.dart`
- [x] T076 [US6] Handle `LoadMoreRequested` with `isLoadingMore` in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T077 [US6] Append results and mount footer in `lib/features/search/presentation/widgets/search_results_list.dart`

**Checkpoint**: Manual pagination complete without infinite scroll.

---

## Phase 9: Polish & Cross-Cutting Concerns

**Purpose**: Accessibility, performance, lifecycle safety, and full validation.

- [x] T078 [P] Add semantics labels for search field, chips, cards, and recent deletes in `lib/features/search/presentation/widgets/`
- [x] T079 [P] Add `BlocSelector` rebuild scopes for header, results, recents, and footer in `lib/features/search/presentation/pages/search_page.dart`
- [x] T080 Verify debounce timer and `CancelToken` disposal in `SearchBloc.close()` in `lib/features/search/presentation/bloc/search_bloc.dart`
- [x] T081 [P] Page accessibility test autofocus and screen reader labels in `test/features/search/pages/search_accessibility_test.dart`
- [x] T082 Optional `AppBackgroundPattern` dashboard variant on `SearchPage` in `lib/features/search/presentation/pages/search_page.dart`
- [x] T083 Run `dart format .` and `flutter analyze` on `lib/features/search/` and `lib/shared/widgets/node_cards/`
- [x] T084 Run full search and dashboard card test suites per `specs/004-unified-global-search/quickstart.md`
- [x] T085 Mark completed tasks and validate quickstart manual checklist in `specs/004-unified-global-search/quickstart.md`

---

## Dependencies & Execution Order

### Phase Dependencies

- **Setup (Phase 1)**: No dependencies — start immediately
- **Foundational (Phase 2)**: Depends on Setup — **BLOCKS all user stories**
- **User Stories (Phases 3–8)**: All depend on Foundational completion
  - US1 (P1) first for MVP
  - US2 and US3 (P1) sequential after US1 core or parallel if staffed
  - US4–US6 (P2/P3) after P1 card and bloc exist
- **Polish (Phase 9)**: Depends on desired user stories being complete

### User Story Dependencies

| Story | Depends on | Notes |
| ----- | ---------- | ----- |
| US1 | Foundational | MVP — page, bloc, basic results, navigation |
| US2 | US1 bloc + page shell | Adds chips; independently testable |
| US3 | Foundational `NodeCardBase` | Rich cards; can parallel US2 after US1 |
| US4 | US1 page shell | State views overlay any results |
| US5 | US4 initial empty view | Recent section lives in empty state |
| US6 | US1 results list + repository | Pagination extends existing flow |

### Within Each User Story

- Tests written first (fail before implementation)
- Models/services before widgets
- Bloc events before page integration
- Story checkpoint before next priority

### Parallel Opportunities

- **Phase 1**: T003–T008 all parallel
- **Phase 2**: T009–T013, T019–T022, T030–T031 parallel groups
- **US1 tests**: T032–T035 parallel
- **US3 + US2**: After US1, different developers on chips vs cards
- **US4 skeleton widgets**: T059–T063 parallel

---

## Parallel Example: User Story 1

```bash
# Tests first (parallel):
T032: test/features/search/bloc/search_bloc_test.dart
T033: test/features/search/widgets/search_field_test.dart
T034: test/features/search/pages/search_page_test.dart
T035: test/features/search/pages/search_navigation_test.dart

# Widgets (parallel after bloc interface exists):
T038: lib/features/search/presentation/widgets/search_field.dart
T039: lib/features/search/presentation/widgets/search_header.dart
```

---

## Parallel Example: Foundational Card Extraction

```bash
# Shared primitives (parallel):
T009: node_card_thumbnail.dart
T010: node_card_tags.dart
T011: node_type_badge.dart
T012: node_hierarchy_path.dart
T013: node_card_tap_scale.dart

# Then sequentially:
T014: node_card_base.dart
T015: dashboard_preview_thumbnail_card.dart refactor
T016: dashboard_recent_row.dart refactor
T018: dashboard widget regression tests
```

---

## Implementation Strategy

### MVP First (User Story 1 Only)

1. Complete Phase 1: Setup
2. Complete Phase 2: Foundational (CRITICAL)
3. Complete Phase 3: User Story 1
4. **STOP and VALIDATE**: Dashboard → search → results → details
5. Demo MVP

### Incremental Delivery

1. Setup + Foundational → shared cards + data layer ready
2. US1 → core search (MVP)
3. US2 + US3 → filters + rich cards (P1 complete)
4. US4 → state polish
5. US5 → recent searches
6. US6 → pagination
7. Polish → a11y, analyze, full test pass

### Suggested MVP Scope

**Phases 1–3 only** (T001–T043): Delivers open search, debounced unified results,
and navigation — minimum shippable search.

---

## Notes

- Reuse `DashboardShimmer`, `DashboardSkeletonBox`, `DashboardAnimationSpecs`, and
  `DashboardResponsiveContainer` — do not duplicate
- Whitespace-only queries must not call API
- Cache key: `"$query|$filter|$offset"`
- Debounce: 400 ms; skeleton count: 6; page size: 20; recents cap: 10
- Commit after each phase checkpoint
- Avoid editing same file in parallel tasks without ordering

---

## Task Summary

| Phase | Task IDs | Count |
| ----- | -------- | ----- |
| Setup | T001–T008 | 8 |
| Foundational | T009–T031 | 23 |
| US1 | T032–T043 | 12 |
| US2 | T044–T048 | 5 |
| US3 | T049–T055 | 7 |
| US4 | T056–T066 | 11 |
| US5 | T067–T072 | 6 |
| US6 | T073–T077 | 5 |
| Polish | T078–T085 | 8 |
| **Total** | **T001–T085** | **85** |
