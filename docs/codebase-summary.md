# Codebase Summary

Last updated: 2026-03-19

## Workspace Shape
- `podcast_flutter/`: Flutter mobile client
- `podcast_backend/src/`: Express/Postgres backend
- `plans/`: implementation plans

## Frontend Summary

### Entry
- `podcast_flutter/lib/main.dart`: app bootstrap, theme, `AppService`, router

### Features
- `features/explore/`: podcast discovery
- `features/search/`: real podcast search, paste URL, RSS import, local audio import
- `features/episode/`: podcast detail, follow CTA, inline episode search
- `features/podcast_player/`: full player, mini player, Up Next, sleep timer
- `features/queue/`: queue UI
- `features/my_library/`: following, downloads, local files, continue-listening cards
- `features/onboard/`: onboarding/login
- `features/setting/`: settings

### Services
- `api_service.dart`: Dio wrapper, auth retry, podcast/episode fetch, podcast search
- `audio_player_service.dart`: singleton `AudioPlayer`
- `queue_service.dart`: queue state used by player and queue UI
- `local_storage_service.dart`: imported podcast IDs, local audio imports, playback checkpoints
- `player_state_service.dart`: shared mini-player/full-player state bridge
- `database/app_database.dart`: Drift local DB
- `auth_service.dart`: token + device id

## Backend Summary

### Entry
- `podcast_backend/src/index.js`: boots Express, mounts routes, connects DB

### Routes
- `auth.routes.js`: `device_id` login
- `podcasts.routes.js`: list/search/detail/add/delete podcast
- `episodes.routes.js`: search/detail/list-by-podcast/delete

### Services & Repositories
- `services/crawler.service.js`: crawl and save RSS feed
- `services/rssParser.service.js`: parse RSS/XML
- `services/auth.service.js`: auth logic
- `repositories/*.js`: PostgreSQL access for podcasts/episodes

### Database
- `models/schema.sql`: `podcasts`, `episodes`, `users`, `sessions`

## Current State
- Search screen now uses the backend podcast search API
- RSS modal only exposes the primary CTA after valid preview detection
- Episode screen follow/search flow is usable and no longer dead
- Player persists local resume checkpoints for remote episodes and local files
- Up Next is backed by the real queue service
- Library can surface recent progress from saved checkpoints

## Best Starting Points For Future Work
- Search/import: `podcast_flutter/lib/features/search/`
- Episodes screen: `podcast_flutter/lib/features/episode/`
- Player/queue/progress: `podcast_flutter/lib/features/podcast_player/` and `podcast_flutter/lib/services/`
- API contracts: `podcast_backend/src/routes/`
