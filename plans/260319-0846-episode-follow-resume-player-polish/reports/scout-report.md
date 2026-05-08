# Scout Report

## Relevant Files

- `podcast_flutter/lib/features/episode/episode_screen.dart` - Episode header still shows `Subscribe` / `Subscribed`; search icon is dead; per-episode add action is empty.
- `podcast_flutter/lib/features/episode/episode_viewmodel.dart` - Already has `searchController`, debounce, and local episode filtering; follow state is local-only.
- `podcast_flutter/lib/features/search/search_screen.dart` - Search tab UI renders mock discoveries and quick actions.
- `podcast_flutter/lib/features/search/search_viewmodel.dart` - Loads mock search data; RSS modal and import flows are wired from here.
- `podcast_flutter/lib/features/search/modals/rss_modal.dart` - Valid RSS detection already exists via `_previewData`, but CTA always renders.
- `podcast_flutter/lib/features/podcast_player/player_screen.dart` - Title is single-line; Up Next tap is empty; sleep footer shows only ON/OFF.
- `podcast_flutter/lib/features/podcast_player/player_viewmodel.dart` - Tracks live progress in memory; no persisted resume; queue count hardcoded `0`; sleep timer modal logic incomplete.
- `podcast_flutter/lib/features/podcast_player/modals/upnext_modal.dart` - Demo-only modal with duplicate queue model and sample data.
- `podcast_flutter/lib/features/podcast_player/modals/sleeptimer_modal.dart` - UI exists, but modal returns stale settings.
- `podcast_flutter/lib/services/api_service.dart` - Missing frontend methods for podcast search; already supports add/details/episodes.
- `podcast_flutter/lib/services/local_storage_service.dart` - Stores imported podcast IDs and local audio imports only.
- `podcast_flutter/lib/services/player_state_service.dart` - Keeps transient mini-player state only.
- `podcast_flutter/lib/services/queue_service.dart` - Real queue exists and is usable for Up Next.
- `podcast_flutter/lib/features/my_library/my_library_viewmodel.dart` - Library progress models exist but are not hydrated from persistent playback state.
- `podcast_backend/src/routes/podcasts.routes.js` - Real `/api/podcasts/search` endpoint already exists.
- `podcast_backend/src/routes/episodes.routes.js` - Real `/api/episodes/search` endpoint already exists.
- `podcast_backend/src/models/schema.sql` - No follow or playback progress persistence schema.

## Findings

- Backend already supports search. Frontend does not use it.
- Current "subscribe" semantics are local/UI-ish, not true user-scoped backend follow state.
- Playback progress and queue are client-local today. Progress is transient; queue is in-memory.
- Player footer and modals are partly polished visually but not wired to real state.

## Implementation Bias

- Keep this batch local-first.
- Reuse imported podcast IDs as follow state now.
- Do not add backend schema/API for follow or playback progress in this iteration.

## Unresolved Questions

- None for planning. Chosen direction: local-first follow and resume.
