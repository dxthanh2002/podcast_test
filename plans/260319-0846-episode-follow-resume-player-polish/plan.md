---
title: "Episode follow, resume progress, and player polish"
description: "Plan for episode follow/search, RSS import gating, local playback resume, and player queue/sleep polish."
status: completed
priority: P2
effort: 10h
branch: master
tags: [flutter, player, search, rss, local-persistence]
created: 2026-03-19
---

# Overview

Local-first implementation shipped. No backend schema or follow/progress APIs were added in this iteration.

## Phases

| Phase | Description | Status | File |
|-------|-------------|--------|------|
| 01 | Episode screen follow copy + search UI wiring | completed | [phase-01-episode-follow-and-search.md](./phase-01-episode-follow-and-search.md) |
| 02 | Search screen real API search + RSS CTA gating | completed | [phase-02-search-and-rss-import.md](./phase-02-search-and-rss-import.md) |
| 03 | Local playback progress persistence + resume | completed | [phase-03-local-progress-persistence.md](./phase-03-local-progress-persistence.md) |
| 04 | Player title, Up Next queue, sleep countdown | completed | [phase-04-player-queue-and-sleep-polish.md](./phase-04-player-queue-and-sleep-polish.md) |
| 05 | Validation + docs sync | completed | [phase-05-validation-and-docs.md](./phase-05-validation-and-docs.md) |

## Reports

- [Scout report](./reports/scout-report.md)
- [Research report](./reports/research-report.md)

## Dependency Order

- 01 -> 02 -> 03 -> 04 -> 05
- Phase 04 was implemented on the shared local persistence and queue service work from phases 02-03.

## Key Decisions

- `subscribe/subscribed/subscription` user-facing copy became `follow/following` in touched flows.
- Follow state stayed local by reusing imported podcast IDs.
- Playback resume stayed local with stable composite keys.
- Resume threshold clears checkpoints at `>= 95%` or near file end.
- Up Next now reuses `QueueService.instance` instead of modal-only sample data.
- Sleep timer now round-trips settings and shows live footer state.

## Main Files

- `podcast_flutter/lib/features/episode/episode_screen.dart`
- `podcast_flutter/lib/features/episode/episode_viewmodel.dart`
- `podcast_flutter/lib/features/search/search_screen.dart`
- `podcast_flutter/lib/features/search/search_viewmodel.dart`
- `podcast_flutter/lib/features/search/modals/rss_modal.dart`
- `podcast_flutter/lib/features/podcast_player/player_screen.dart`
- `podcast_flutter/lib/features/podcast_player/player_viewmodel.dart`
- `podcast_flutter/lib/features/podcast_player/modals/upnext_modal.dart`
- `podcast_flutter/lib/features/podcast_player/modals/sleeptimer_modal.dart`
- `podcast_flutter/lib/features/my_library/my_library_viewmodel.dart`
- `podcast_flutter/lib/services/api_service.dart`
- `podcast_flutter/lib/services/local_storage_service.dart`
- `podcast_flutter/lib/services/player_state_service.dart`
- `podcast_flutter/lib/services/queue_service.dart`

## Biggest Risks

- Whole-project shell `flutter analyze` remains blocked by the local environment missing `git` in `PATH`.
- Audio-heavy flows still need manual device smoke coverage.
- Test coverage for search/player regressions is still thin.

## Success Criteria

- Episode screen shows `Follow` / `Following` correctly and the search icon opens usable episode search.
- Search tab uses real podcast search API and RSS modal only shows the primary CTA after valid detection.
- Partially listened episodes resume at last position for both remote episodes and local imports.
- Player title shows at least 2 lines, Up Next opens real queue, and sleep timer displays live countdown.
- Touched Flutter files analyze cleanly.

## Validation Summary

- `mcp__dart__analyze_files` passed on all touched Flutter files.
- `flutter test test/widget_test.dart` passed.
- Review findings on destructive clear behavior, local queue ID collisions, stale search loading, and checkpoint write races were fixed before closeout.

## Unresolved Questions

- Manual device smoke test for remote/local resume, Up Next reorder/jump, and sleep timer expiry still recommended.

