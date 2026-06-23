# API Contract: Unified Global Search

## Endpoint

### `GET /search`

Authenticated. Bearer token required.

#### Query Parameters

| Param | Required | Type | Notes |
| ----- | -------- | ---- | ----- |
| `q` | Yes | string | Search text; case-insensitive substring |
| `type` | No | enum | `SPACE` \| `CONTAINER` \| `ITEM` |
| `limit` | No | integer | Default 20 for client |
| `offset` | No | integer | Default 0; incremented by 20 for Load More |

#### Search Fields (server-side)

- `name`
- `description`
- `tags`

Case-insensitive substring matching.

#### Filter Mapping (client)

| UI chip | `type` param |
| ------- | ------------ |
| All | omitted |
| Spaces | `SPACE` |
| Containers | `CONTAINER` |
| Items | `ITEM` |

#### Success Response `200`

```json
{
  "data": [
    {
      "id": "string",
      "type": "SPACE",
      "name": "string",
      "parentId": "string | null",
      "spaceId": "string",
      "images": [
        {
          "id": "string",
          "url": "https://example.com/image.jpg",
          "altText": "string",
          "sortOrder": 0,
          "createdAt": "2026-06-10T07:15:02.290Z"
        }
      ],
      "metadata": {},
      "tags": ["string"],
      "description": "string",
      "quantity": 0,
      "createdAt": "2026-06-10T07:15:02.290Z",
      "updatedAt": "2026-06-10T07:15:02.290Z"
    }
  ]
}
```

Envelope unwrapped by `ApiClient` — parser receives `data` array directly.

#### Error Response

Standard `{ "error": { "code", "message" } }` via existing `ApiException`.

#### Client Implementation

```dart
// lib/features/search/data/search_api.dart
Future<List<StorageNode>> search({
  required String query,
  SearchFilter filter = SearchFilter.all,
  int limit = 20,
  int offset = 0,
  CancelToken? cancelToken,
});
```

#### Pagination Rules

- Initial: `limit=20`, `offset=0`
- Load More: `offset += 20`
- `hasMore = results.length == limit`
- Hide Load More when `results.length < limit`

#### Cancellation

Each debounced search creates a new `CancelToken`. Prior token cancelled when
query or filter changes before completion.
