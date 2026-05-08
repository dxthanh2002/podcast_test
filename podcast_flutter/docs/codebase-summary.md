# Codebase Summary

Last updated: 2026-03-12
Work context: D:/Flutter/podcast_flutter

## Directory Structure (lib/)
- **features/**: MVVM-based feature modules.
  - **episode/**: Episode details, pagination, and management.
  - **explore/**: Discovery, featured content, and infinite scroll.
  - **my_library/**: Subscriptions, downloads, and progress tracking.
  - **onboard/**: App initialization and setup flows.
  - **podcast_player/**: Advanced player with ambient UI and palette generation.
  - **queue/**: Playback queue management UI.
  - **search/**: Multi-source search (RSS/URL/Local).
  - **setting/**: User preferences and account settings.
  - **bottom_navigator.dart**: Root navigation with Liquid Tab Bar.
- **services/**: Core infrastructure and business logic.
  - **api_service.dart**: Singleton `Dio` wrapper with auth interceptors.
  - **app.dart**: `AppService` for boot/onboard sequence.
  - **audio_player_service.dart**: `just_audio` session management.
  - **auth_service.dart**: Device IDs/Tokens via `FlutterSecureStorage`.
  - **bubble_service.dart**: Managing floating bubble state.
  - **local_storage_service.dart**: Persistent storage for app data.
  - **player_state_service.dart**: Syncing playback state.
  - **queue_service.dart**: Playback queue logic and persistence.
  - **rss_service.dart**: RSS feed parsing and ingestion.
  - **youtube_download_service.dart**: YouTube audio extraction and storage.
- **widgets/**: Shared components (FloatingBubble, PodcastNetworkImage, etc.).
- **navigation/**: Centralized routing (`router.dart`, `routes.dart`).
- **theme/**: Material 3 dark theme, typography, and colors.
- **models/**: Domain entities (Podcast, Episode, PagedResponse).

## Key Modules
- **Application Root**: `lib/main.dart` initializes `MultiProvider` with global services and sets up `MaterialApp`.
- **Navigation**: `AppRouter` handles dynamic route generation with `AppRoutes` constants.
- **Services layer**: Robust singleton services handle all cross-cutting concerns, abstracting infrastructure from features.
- **Ambient UI Engine**: Integrated within the player feature, utilizing `palette_generator` to adapt UI colors to currently playing content.

## State Management Pattern
- **MVVM**: Each feature consists of a View (Screen) and a ViewModel (`ChangeNotifier`).
- **Provider**: ViewModels are provided to screens, ensuring reactive updates and clean lifecycle management.
- **Service Injection**: Services are typically provided at the root level via `MultiProvider`.

## Theme System
- Full Material 3 implementation.
- Dark mode optimized with a custom slate palette and primary blue.
- Responsive typography using `Spline Sans`.

## Implementation Status
- **Floating Bubble**: Fully implemented for global shortcuts and status.
- **Queue Service**: Operational for managing playback sequence.
- **Authorized Source Gating**: Implemented in `ApiService` and `AuthService`.
- **Local Persistence**: Integrated via `LocalStorageService`.

## Notable Implementation Details
- **Sliver-based Scrolling**: Extensively used in `Explore` and `Episode` screens for smooth performance.
- **Auth Interceptors**: `ApiService` automatically handles token injection and refresh.
- **Audio Session Management**: `AudioPlayerService` ensures high-quality playback with background support.
