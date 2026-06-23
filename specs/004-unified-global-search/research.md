# Research: Unified Global Search

## Decision: Extract `NodeCardBase` from Dashboard Cards

**Decision**: Refactor `DashboardPreviewThumbnailCard` and `DashboardRecentRow` to
delegate shared visual primitives to `lib/shared/widgets/node_cards/node_card_base.dart`
before building Search UI.

**Rationale**: Both dashboard widgets already share thumbnail sizing, border
radius, surface color, border, ink splash, and placeholder image behavior.
Search requires the same DNA plus metadata rows. Extraction prevents duplicate
implementations and satisfies the reuse-first mandate.

**Alternatives considered**:
- Copy dashboard card code into `SearchNodeCard` — rejected; guaranteed visual drift.
- Wrap dashboard widgets from Search — rejected; dashboard cards lack badge, date,
  hierarchy, and tag overflow semantics.

---

## Decision: Dedicated `SearchBloc` with Debounce + CancelToken

**Decision**: Use `SearchBloc` (not `DashboardBloc` or cubit) with an internal
400 ms debounce timer, monotonic request generation counter, and Dio `CancelToken`
per in-flight search.

**Rationale**: Search has distinct lifecycle (autofocus field, filter chips, cache,
pagination, recent searches). `bloc_test` supports async debounce verification.
Dio cancellation aligns with existing `StorageApi` network stack.

**Alternatives considered**:
- `SearchCubit` — viable but bloc events clearer for `QueryChanged` vs `FilterChanged`.
- Stream debounce in widget — rejected; harder to test and cancel network from UI.

---

## Decision: Cache Key `query + filter + offset`

**Decision**: Session-scoped `Map<String, SearchResultPage>` keyed by
`"${normalizedQuery}|${filter.name}|$offset"`.

**Rationale**: Spec requires cache by query and filter. Including offset prevents
Load More from overwriting page-0 cache. Normalizing query (trim, lowercase) avoids
duplicate entries for `"Office"` vs `"office "` if product agrees — store display
query separately in state.

**Alternatives considered**:
- Cache only first page — rejected; Load More would re-fetch page 0.
- Disk cache — out of scope; session memory sufficient for MVP.

---

## Decision: Recent Searches via `shared_preferences`

**Decision**: Add `shared_preferences` and persist JSON list of
`RecentSearchEntry(query, searchedAt)` capped at 10 unique queries (most recent first).

**Rationale**: Spec requires cross-session reuse. `flutter_secure_storage` is for
secrets; recent queries are non-sensitive preference data.

**Alternatives considered**:
- In-memory only — rejected; violates spec cross-session requirement.
- Hive/isar — rejected; unnecessary dependency for 10 strings.

---

## Decision: Pagination with `limit` + `offset`

**Decision**: Initial `GET /search?q=&limit=20&offset=0`. Load More increments
`offset` by 20. `hasMore` when returned count equals `limit`.

**Rationale**: Manual pagination requires a continuation mechanism. Offset is the
simplest contract extension when cursor is unspecified. Matches node explorer
page-size conventions (20).

**Alternatives considered**:
- Cursor token — better at scale but not specified; can migrate later.
- Increase limit only — rejected; breaks consistent page sizes.

---

## Decision: Hierarchy Resolution — Best-Effort Async

**Decision**: `SearchHierarchyResolver` builds display path from `StorageNode`
fields: Space name from cached `spaceId` lookup; container chain via
`getContainerTree(parentId)` only when parent is container; format
`Space > Container > …` with `>` separator. Failures yield partial path or empty
row without blocking card render.

**Rationale**: Search API returns flat nodes without path array. Reusing
`NodeBreadcrumbResolver` logic per result is expensive for 20 cards. Lazy per-card
resolution after first paint keeps skeleton-to-results transition fast.

**Alternatives considered**:
- Block results until all paths resolve — rejected; violates fast-search UX.
- Require backend path enrichment — preferred long-term; not available in current contract.

---

## Decision: Reuse Dashboard Shimmer and Motion Tokens

**Decision**: Wrap six `SearchCardSkeleton` widgets in existing `DashboardShimmer`;
use `DashboardAnimationSpecs` durations/curves; extend with `SearchAnimationSpecs`
only for page-entry stagger offsets.

**Rationale**: Spec mandates identical shimmer and 250 ms motion. Dashboard
already documents these values in `dashboard_animation_specs.dart`.

**Alternatives considered**:
- New shimmer implementation — rejected.
- `CircularProgressIndicator` — explicitly forbidden by spec.

---

## Decision: Filter Chips — New Widget Using Token Chip Metrics

**Decision**: Create `SearchFilterChips` using `AppTheme.tokens.components.chipHeight`
and `chipRadius`; no existing dashboard chip widget to reuse.

**Rationale**: Dashboard has no filter chip component. Tokens already define chip
dimensions in `design-token.json` / `DesignTokens`.

**Alternatives considered**:
- `FilterChip` defaults — rejected; off-brand without token styling.
- Dropdown filter — rejected; spec requires horizontal chips.

---

## Decision: Search Field — Custom Filled Surface (Not `AppTextField` Default)

**Decision**: Build `SearchField` as filled `Material` surface with soft border,
`radius.md`, focus border accent `primary`, clear icon button — visually related
to dashboard cards (surface + border) rather than platform `SearchBar`.

**Rationale**: Spec says avoid generic platform search bars and relate to card
styling. `AppTextField` can inform focus/error patterns but search needs inline
clear + autofocus + keyboard search action.

**Alternatives considered**:
- Material 3 `SearchBar` widget — rejected; insufficient control for Keeply look.
- Reuse dashboard header icon only — superseded; full page needs embedded field.

---

## Decision: Navigation — `/search` Push from Dashboard

**Decision**: Add `GoRoute(path: '/search', builder: SearchPage)`; dashboard header
`onSearchTap` → `context.push('/search')`; result tap → existing node detail routes
(`/spaces/:id`, `/containers/:id`, `/items/:id`).

**Rationale**: Matches go_router patterns; node details already unified. Hero/shared
element transition attempted via `Hero` tag on thumbnail when image URL stable.

**Alternatives considered**:
- Modal bottom sheet search — rejected; spec requires full-screen page.
- Named route with query param — optional later for deep links; not MVP.
