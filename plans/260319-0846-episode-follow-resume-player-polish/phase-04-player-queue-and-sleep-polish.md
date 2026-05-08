# Phase 04: Player Queue And Sleep Polish

## Context Links

- [Scout report](./reports/scout-report.md)
- [Research report](./reports/research-report.md)
- `podcast_flutter/lib/features/podcast_player/player_screen.dart`
- `podcast_flutter/lib/features/podcast_player/player_viewmodel.dart`
- `podcast_flutter/lib/features/podcast_player/modals/upnext_modal.dart`
- `podcast_flutter/lib/features/podcast_player/modals/sleeptimer_modal.dart`
- `podcast_flutter/lib/services/queue_service.dart`

## Overview

- Priority: High
- Status: completed
- Brief: Player title is more readable, Up Next uses the real queue, and sleep timer state is now meaningful and live.

## Key Insights

- The old Up Next modal duplicated queue data and could not control actual playback.
- Queue state already existed in `QueueService`; the player only needed to consume it.
- Sleep timer needed modal result plumbing plus an absolute expiry time for stable countdown text.

## Requirements

- Player title shows 2-3 lines with access to full text if needed.
- Tapping Up Next opens the real queue modal and reflects actual queue count.
- Queue tap from modal should jump playback using real queue data.
- Sleep timer should support minute countdown and visible remaining time.

## Architecture

- Player view model now listens to queue changes.
- Up Next modal consumes `QueueService` models directly.
- Queue tap removes the chosen item from queue and loads it immediately.
- Sleep timer stores selected mode/settings and derives countdown from expiry timestamp.

## Related Code Files

- Modify: `podcast_flutter/lib/features/podcast_player/player_screen.dart`
- Modify: `podcast_flutter/lib/features/podcast_player/player_viewmodel.dart`
- Modify: `podcast_flutter/lib/features/podcast_player/modals/upnext_modal.dart`
- Modify: `podcast_flutter/lib/features/podcast_player/modals/sleeptimer_modal.dart`
- Modify: `podcast_flutter/lib/services/queue_service.dart`

## Implementation Steps

1. Relax title truncation to 2-3 lines.
2. Source queue count from `QueueService`.
3. Wire footer Up Next pill to a real queue modal.
4. Replace sample queue modal models with service-backed models.
5. Implement jump-to-queued-item behavior.
6. Fix sleep timer modal result plumbing.
7. Show live countdown text in the footer.

## Todo List

- [x] Expand title layout
- [x] Wire queue count
- [x] Wire Up Next tap to modal
- [x] Refactor modal to real queue data
- [x] Fix sleep timer modal result
- [x] Show countdown text in footer

## Success Criteria

- Footer queue count is accurate.
- Up Next opens and can control playback order.
- Sleep timer shows meaningful state, not just ON/OFF.
- End-of-episode and minute-based behavior are explicit and reliable.

## Risk Assessment

- Queue and timer behavior still deserve emulator/device smoke coverage.

## Security Considerations

- None beyond existing local state.

## Next Steps

- Phase 05 validates regressions and syncs docs.
