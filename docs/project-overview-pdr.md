# Project Overview PDR

Last updated: 2026-03-19

## Product Summary
PODCAST is a podcast listening app with a Flutter mobile client and a Node.js/Express backend. The current product goal is a local-first listening experience where users can discover, import, follow, download, and resume audio with a predictable player flow.

## Problem
- Users need one app that supports both standard RSS sources and manual import flows.
- The app needs to work for online and offline listening.
- Search, follow state, queue, sleep timer, and playback resume need to feel cohesive even before server-side personalization exists.

## Primary Goals
- Discover and search podcasts from the API
- Import podcasts via RSS feed
- Play remote episodes and local audio with resume support
- Keep queue and mini-player behavior consistent with the full player
- Maintain anonymous device-based auth

## Non-Goals
- Server-side follow state in this iteration
- Server-side playback progress APIs in this iteration
- Social features
- Multi-user profiles on one device
- CMS/admin dashboard

## Current Scope

### Frontend
- Explore, Search, Episodes, My Library, Player, Queue, Settings, Onboarding
- Provider + ChangeNotifier
- Centralized routing via `navigation/router.dart`
- Local follow semantics backed by imported podcast IDs
- Local playback checkpoints for remote and local audio

### Backend
- `/api/auth/login`
- `/api/podcasts`
- `/api/podcasts/search`
- `/api/podcasts/:id`
- `/api/podcasts/:id/episodes`
- `/api/podcasts/add`
- `/api/episodes/search`
- `/api/episodes/:id`

## Functional Requirements
- User can complete onboarding and anonymous login
- User can search podcasts from the real backend search endpoint
- User can preview an RSS feed before the follow/import CTA appears
- User can follow podcasts locally from search and episode flows
- User can play an episode or local audio and resume unfinished playback later
- User can manage Up Next queue state from real queue data
- User can see meaningful sleep timer state in the player footer

## Non-Functional Requirements
- UI remains consistent with the dark theme
- Playback session is shared between full player and mini player
- Networking has timeout and auth retry behavior
- Resume persistence avoids key collisions between remote and local audio
- Queue and timer state changes should stay predictable across modal interactions

## Key Risks
- Full-project analysis is blocked in the current shell by missing `git` in `PATH`
- Automated coverage for search/player flows is still thin
- API base URL is still hardcoded in the app
- Root docs and subproject docs still overlap in some areas

## Success Criteria
- Search uses real backend data instead of mock discovery data
- RSS modal does not expose a dead-end CTA before valid preview detection
- Remote episodes and local imports resume from saved local checkpoints unless effectively completed
- Up Next reflects real queue contents and sleep timer shows live remaining state
- Root docs reflect the shipped behavior accurately
