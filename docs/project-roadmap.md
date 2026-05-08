# Project Roadmap

Last updated: 2026-03-19

## Phase 1: Foundation
Status: Mostly complete

- Flutter app skeleton
- Backend API skeleton
- Device auth
- Basic podcast and episode listing
- Core player service

## Phase 2: Core Listening Experience
Status: Mostly complete

- Queue management wired into full player Up Next flow
- Offline downloads
- Mini player/full player cohesion
- Local resume listening progress for remote and imported audio
- Sleep timer state/countdown polish

## Phase 3: Discovery and Import
Status: Mostly complete

- Real podcast search backed by API
- RSS import validation + gated CTA
- Follow/following wording in touched user flows
- Better import UX and feed preview

## Phase 4: Library and Personalization
Status: In progress

- Follow state consistency across touched surfaces
- Continue listening cards hydrated from local checkpoints
- Listening history still limited
- Notification preferences remain basic

## Phase 5: Hardening
Status: Planned

- Replace remaining mock data
- Improve test coverage for search/player flows
- Remove hardcoded environment config
- Tighten error handling and retry behavior

## Immediate Priorities
1. Run manual smoke for resume, Up Next reorder/jump, and sleep timer expiry
2. Add targeted tests for search, checkpoint persistence, and player queue/timer logic
3. Restore full-project `flutter analyze` in an environment with `git` available in `PATH`
4. Continue removing remaining frontend mock data

## Success Indicators
- User can discover and import without dead UI states
- User can leave a partially played episode and resume correctly
- Queue and player actions behave predictably
- Analyze/tests pass reliably
