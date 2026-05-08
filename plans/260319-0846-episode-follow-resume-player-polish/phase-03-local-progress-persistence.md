# Phase 03: Local Progress Persistence

## Context Links

- [Scout report](./reports/scout-report.md)
- [Research report](./reports/research-report.md)
- `podcast_flutter/lib/services/local_storage_service.dart`
- `podcast_flutter/lib/features/podcast_player/player_viewmodel.dart`
- `podcast_flutter/lib/services/player_state_service.dart`
- `podcast_flutter/lib/features/my_library/my_library_viewmodel.dart`

## Overview

- Priority: High
- Status: completed
- Brief: Partial listening progress now persists locally and resumes for remote episodes and local imports.

## Key Insights

- Backend still has no playback progress API, so local-first remained the right scope.
- Composite playback keys removed remote/local collision risk.
- Library now hydrates continue-listening cards from saved checkpoints.

## Requirements

- Save playback checkpoints for streamed episodes and local imports.
- Resume from saved position when reopening unfinished audio.
- Clear saved checkpoint when playback reaches completion threshold.
- Expose enough state so library/recent views can surface progress later.

## Architecture

- `LocalStorageService` now persists checkpoint maps.
- Remote keys use `episode:<episodeId>`.
- Local keys use `local:<audioPath>`.
- Player restore happens after source setup, with queued writes serialized to avoid overlap races.

## Related Code Files

- Modify: `podcast_flutter/lib/services/local_storage_service.dart`
- Modify: `podcast_flutter/lib/features/podcast_player/player_viewmodel.dart`
- Modify: `podcast_flutter/lib/services/player_state_service.dart`
- Modify: `podcast_flutter/lib/features/my_library/my_library_viewmodel.dart`

## Implementation Steps

1. Add checkpoint model helpers in local storage service.
2. Define completion rule `>= 95%` or near end-of-file.
3. Save checkpoints from player stream on a throttle.
4. Restore checkpoint after `setUrl` / `setFilePath`.
5. Clear checkpoint on completion.
6. Hydrate library view model with in-progress episode summaries.

## Todo List

- [x] Add playback checkpoint persistence APIs
- [x] Add stable key builder for remote/local audio
- [x] Restore progress on load
- [x] Clear progress on completion
- [x] Surface progress to library state where feasible

## Success Criteria

- Closing and reopening an unfinished episode resumes near the saved point.
- Finished episodes restart from zero.
- No key collisions between remote and local items.

## Risk Assessment

- Manual device validation still needed for long-running playback state timing.

## Security Considerations

- Only non-sensitive playback metadata is stored.
- Checkpoint payload stays bounded and lightweight.

## Next Steps

- Phase 04 consumes queue/progress state for player polish.
