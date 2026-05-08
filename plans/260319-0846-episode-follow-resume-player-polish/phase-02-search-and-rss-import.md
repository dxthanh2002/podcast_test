# Phase 02: Search And RSS Import

## Context Links

- [Scout report](./reports/scout-report.md)
- [Research report](./reports/research-report.md)
- `podcast_flutter/lib/features/search/search_screen.dart`
- `podcast_flutter/lib/features/search/search_viewmodel.dart`
- `podcast_flutter/lib/features/search/modals/rss_modal.dart`
- `podcast_backend/src/routes/podcasts.routes.js`

## Overview

- Priority: High
- Status: completed
- Brief: Search now uses the backend podcast search API and RSS import CTA waits for a valid preview.

## Key Insights

- Backend `GET /api/podcasts/search?q=...` was already enough for this iteration.
- Recent discovery UI was repurposed into recent followed results plus active search results.
- RSS modal friction was solved in the client by inline status and CTA gating.

## Requirements

- Search tab must use real backend data.
- RSS modal must hide primary CTA until a valid feed preview is available.
- Invalid auto-detect should not aggressively spam the user while typing.

## Architecture

- Added `ApiService.searchPodcasts()`.
- Search results are debounced, request-guarded, and mapped into lightweight discovery cards.
- RSS CTA visibility derives from valid preview state, not raw URL text.

## Related Code Files

- Modify: `podcast_flutter/lib/services/api_service.dart`
- Modify: `podcast_flutter/lib/features/search/search_viewmodel.dart`
- Modify: `podcast_flutter/lib/features/search/search_screen.dart`
- Modify: `podcast_flutter/lib/features/search/modals/rss_modal.dart`

## Implementation Steps

1. Add search API client and response mapping.
2. Replace mock discovery bootstrapping with debounced remote search.
3. Keep loading, empty, and short-query states explicit.
4. Hide RSS CTA until preview is valid.
5. Replace invalid autodetect modal spam with inline status.

## Todo List

- [x] Add search API client
- [x] Swap mock search data for API results
- [x] Keep add/follow action consistent with imported podcast handling
- [x] Hide RSS CTA until valid preview exists
- [x] Reduce invalid-URL friction

## Success Criteria

- Searching with 2+ chars hits the backend and renders results.
- RSS follow button is absent until a valid feed is confirmed.
- No dead-end UI remains in Search & Import.

## Risk Assessment

- Search card richness still depends on backend payload shape.
- Device/manual verification still needed for real network latency behavior.

## Security Considerations

- Query input is trimmed before request.
- Feed URL errors stay inline and are not over-logged.

## Next Steps

- Phase 03 persists follow/import-adjacent playback state locally.
