# UI Contract: Unified Global Search

Design sources (required together):
- `.specify/design-token.json`
- `.specify/assets/design-system-v1.jpeg`

Visual parity with Dashboard: primary `#22C55E`, secondary `#0F172A`,
`primaryLight` background, `radius.md` cards, soft borders, dashboard shimmer,
dashboard tap scale `0.97`.

## SearchPage

**Route**: `/search`  
**State source**: `SearchBloc`  
**Layout**: `Scaffold` + `SafeArea` + scrollable body inside `DashboardResponsiveContainer`

Optional: `AppBackgroundPattern` variant `dashboard` for continuity.

---

## Section 1 — SearchHeader

| Element | Spec |
| ------- | ---- |
| Back | `IconButton` ← pop route; semantics "Go back" |
| Search field | Expanded `SearchField` |
| Clear | Visible when `queryText.isNotEmpty`; clears field → `SearchInitial` |

**Spacing**: `spacing.lg` horizontal padding; `spacing.sm` between back and field.

**Animation**: Fade + slide from top, 250 ms on page entry (stagger index 0).

---

## Section 2 — SearchField

| Property | Value |
| -------- | ----- |
| Autofocus | Yes on page open |
| Placeholder | "Search spaces, containers, items, tags..." |
| Style | Filled `surface`, border `border`, `radius.md` |
| Focus | Border `primary`, subtle elevation |
| Keyboard | `TextInputAction.search` triggers `SearchSubmitted` |
| Min touch | Clear button 44×44 |

**Animation**: Stagger index 1, 250 ms fade+slide.

---

## Section 3 — SearchFilterChips

Horizontal `SingleChildScrollView` + `Row` of chips.

| Chip | Label |
| ---- | ----- |
| `all` | All |
| `spaces` | Spaces |
| `containers` | Containers |
| `items` | Items |

| Property | Value |
| -------- | ----- |
| Height | `components.chipHeight` (32) |
| Radius | `components.chipRadius` (pill) |
| Active | Fill `primaryLight`, border `primary`, text `primaryDark` |
| Inactive | Fill `surface`, border `border`, text `textSecondary` |
| Animation | `AnimatedContainer` 200 ms on selection |

**Animation**: Stagger index 2.

---

## Section 4 — Content Area (AnimatedSwitcher)

Transition: 250 ms fade between state widgets. Key by `runtimeType + query + filter`.

### A. SearchInitialEmptyView

Shown when no active search query.

| Element | Content |
| ------- | ------- |
| Illustration | Large search icon or asset; `primary` accent |
| Title | "Find anything instantly" |
| Subtitle | "Search by name, description, or tags." |
| Below | `SearchRecentSection` if entries exist |

### B. SearchResultsSkeleton

Six `SearchCardSkeleton` in `DashboardShimmer`. No spinner.

### C. SearchNoResultsView

| Element | Content |
| ------- | ------- |
| Illustration | Search-off style icon |
| Title | "No results found" |
| Subtitle | "Try another keyword or check your spelling." |

### D. SearchResultsList

`ListView.builder` with `SearchNodeCard` per row.

| Property | Value |
| -------- | ----- |
| Separator | `spacing.md` vertical gap |
| Padding | `spacing.lg` horizontal |
| Card animation | Fade + translateY(8), 250 ms, 30 ms stagger |
| Footer | `SearchPaginationFooter` when `hasMore` |

### E. SearchErrorView

Recoverable message + Retry button; reuse error tone from `DashboardErrorView`.

---

## SearchNodeCard (extends NodeCardBase)

Full-width card. Dashboard card surface: white, `radius.md`, border `border`.

### Top Row

```
[Type Badge]                    [Relative Updated Date]
```

| Type | Badge icon | Label |
| ---- | ---------- | ----- |
| Space | `Icons.grid_view` | Space |
| Container | `Icons.inventory_2_outlined` | Container |
| Item | `Icons.package_2_outlined` | Item |

Badge: pill, high contrast, `caption` text.

Date: `caption`, `textTertiary`, relative format from `updatedAt`.

### Thumbnail

| Case | Display |
| ---- | ------- |
| Has image | First by `sortOrder`, `CachedNetworkImage`, rounded `radius.sm` |
| No image | Type placeholder icon centered on `primaryLight` background |

Reuse `NodeCardThumbnail` dimensions from dashboard row/card constants.

### Main Content

| Field | Style | Rules |
| ----- | ----- | ----- |
| Title | `titleMedium`, `textPrimary` | Max 2 lines ellipsis |
| Description | `body`, `textSecondary` | Max 2 lines; hidden if empty |
| Tags | `NodeCardTags` | Up to 3 as `#tag`; `+N` overflow |
| Hierarchy | `NodeHierarchyPath` | `caption`, `textTertiary`; `>` separator |
| Metadata | `caption` | Item quantity; container parent; hide if empty |

### Interaction

- `InkWell` / tap scale 0.97
- Semantics: "Search result, [type] [name], located in [path]"
- Tap → node detail route

### Hero (optional)

Tag: `'search-thumb-${node.id}'` when `thumbnailUrl != null`.

---

## SearchRecentSection

| Element | Spec |
| ------- | ---- |
| Header | "Recent Searches" `titleSmall` |
| Row | Query text + delete icon button |
| Tap row | Re-run query |
| Delete | 44×44 target; removes single entry |
| Max visible | 10 |

---

## SearchPaginationFooter

| State | Display |
| ----- | ------- |
| `hasMore && !loading` | `AppButton` or text button "Load More" |
| `loadingMore` | Inline skeleton bar or subtle shimmer on button |
| `!hasMore` | Hidden |

Manual tap only — no infinite scroll.

---

## SearchCardSkeleton

Based on `NodeCardBase` layout proportions inside `DashboardShimmer`:

- Top row: two pill boxes
- Thumbnail: rectangle matching search card height
- Title bar: 70% width
- Description: two lines 90% / 60%
- Tags: three pill boxes

---

## Accessibility Checklist

- [ ] Search field autofocus announced appropriately
- [ ] Filter chips have selected state semantics
- [ ] Each result card combined label includes type, name, location
- [ ] Recent search delete buttons labeled per query
- [ ] Load More button minimum 44×44
- [ ] Badges meet contrast on `primaryLight` fills
- [ ] Supports system text scaling without overflow clipping on title
