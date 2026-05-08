# System Architecture

Last updated: 2026-03-19

## High-Level

```mermaid
flowchart LR
  A["Flutter App"] --> B["ApiService (Dio)"]
  B --> C["Express API"]
  C --> D["PostgreSQL"]
  A --> E["Local Storage / Drift"]
  A --> F["AudioPlayerService / just_audio"]
  A --> G["QueueService"]
  F --> H["PlayerStateService"]
```

## Frontend Architecture

### Presentation Layer
- Screen widgets grouped by feature
- `Provider` injects feature view models
- `navigation/router.dart` handles route entrypoints

### State Layer
- `AppService`: boot, onboarding, app-level config
- Feature view models: expose UI state + commands
- `PlayerStateService`: bridges full player and mini player

### Service Layer
- `ApiService`: HTTP client + auth interceptor + podcast search
- `AuthService`: device id/token storage
- `AudioPlayerService`: playback singleton
- `QueueService`: queue state for player and queue UI
- `LocalStorageService`: lightweight persistence for imports and checkpoints
- `AppDatabase`: Drift local database

## Backend Architecture

### Transport
- Express JSON API
- `helmet()` for baseline hardening

### Route Layer
- `auth.routes.js`
- `podcasts.routes.js`
- `episodes.routes.js`

### Domain/Data Layer
- `services/`: auth, crawl, RSS parse
- `repositories/`: PostgreSQL queries
- `config/database.js`: DB connection bootstrap

## Main Data Flows

### Anonymous Auth
1. Client gets or creates `device_id`
2. `ApiService` calls `POST /api/auth/login`
3. Backend creates or validates user/session JWT
4. Client stores token in secure storage

### Podcast Discovery And Import
1. User searches podcasts or opens RSS import
2. Frontend calls search endpoint or previews RSS feed client-side
3. Backend returns podcast data or saves a new feed on import
4. Client stores followed/imported podcast IDs locally for current iteration semantics

### Playback Resume
1. User opens a remote episode or local file
2. Player loads source through `AudioPlayerService`
3. `LocalStorageService` restores saved checkpoint if unfinished
4. Position updates persist throttled checkpoints back to local storage
5. Library reads checkpoints to surface continue-listening cards

### Queue And Sleep Flow
1. User adds items into `QueueService`
2. Full player footer reads queue count and opens Up Next modal
3. Selecting a queued item loads it immediately in player
4. Sleep timer stores active mode/settings and derives live footer state from expiry data

## Persistence Boundaries
- Server:
  - podcast/episode metadata
  - user/session auth
- Client:
  - token/device state
  - imported/followed podcast IDs
  - imported local audio metadata
  - playback checkpoints
  - queue/runtime player state
  - offline/download data

## Architectural Debt
- API base URL is still hardcoded in client code
- Full-project shell `flutter analyze` is blocked by missing `git` in local shell `PATH`
- Automated coverage for search/player changes is still thin
- Some root/subproject docs can still drift if not kept in sync
