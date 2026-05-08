# System Architecture

Last updated: 2026-03-12

## Layered Overview
- **Presentation (UI)**: Material 3 Flutter widgets organized by feature.
- **State (ViewModels)**: `ChangeNotifier` classes that handle business logic and expose state to UI via `Provider`.
- **Infrastructure (Services)**: Singleton services that abstract cross-cutting concerns (Network, Audio, Auth, Storage).
- **Navigation**: Centralized `AppRouter` using `onGenerateRoute` with typed `AppRoutes` constants.
- **Theme Engine**: Material 3 implementation with custom typography and ambient UI (dynamic palette generation).

## Data Flow (Happy Path)
1. **User Interaction**: User interacts with a UI component (e.g., searches for a podcast).
2. **ViewModel Action**: UI calls a method on the `ViewModel` (e.g., `_viewModel.search(query)`).
3. **Service Call**: `ViewModel` communicates with the appropriate `Service` (e.g., `_apiService.searchPodcasts(query)`).
4. **Data Retrieval**: `Service` fetches data from a source (e.g., API, RSS feed, local DB).
5. **State Update**: `ViewModel` processes the result and updates its internal state.
6. **UI Rebuild**: `ViewModel` calls `notifyListeners()`, causing `Provider` consumers in the UI to rebuild with new state.

## Core Infrastructure Services
- **AppService**: Manages the application's boot, onboarding, and initialization sequence.
- **ApiService**: A singleton wrapper around `Dio` for all network communication, including auth interceptors.
- **AudioPlayerService**: Manages the `just_audio` session, handling playback, state, and background audio support.
- **AuthService**: Handles authentication, device registration, and secure token storage via `FlutterSecureStorage`.
- **QueueService**: Manages the playback queue, including state, persistence, and navigation.
- **LocalStorageService**: Provides a unified interface for persistent app data and caching.
- **RssService**: Handles the ingestion and parsing of podcast RSS feeds.
- **YoutubeDownloadService**: Manages YouTube audio extraction and storage for offline playback.

## Navigation System
- **Centralized Routing**: `AppRouter` (in `navigation/router.dart`) handles all dynamic route generation.
- **Liquid Tab Bar**: Integrated in `BottomNavigator` for a smooth, interactive navigation experience between core tabs.
- **Status & Shortcuts**: `FloatingBubbleOverlay` provides global shortcuts and app-wide status updates.

## Theme & Visual System
- **Material 3**: Full implementation of the Material 3 design system.
- **Dark Mode**: Optimized for high contrast and readability in low-light environments.
- **Ambient UI**: Dynamically adjusts UI colors (e.g., background, highlights) based on the currently playing episode's album art using `palette_generator`.
- **Sliver Architecture**: Extensively used for complex, high-performance scrolling experiences.

## Persistence & Caching
- **Local Database**: Integrated via `LocalStorageService` for subscriptions, progress tracking, and search history.
- **Secure Storage**: Sensitive data (tokens, IDs) is stored using `FlutterSecureStorage`.
- **Download Manager**: Orchestrates file downloads and persistence for offline listening.

## Extensibility & Future Scaling
- **Mock to Real Migration**: Easily replace mock service implementations with real-world providers.
- **Feature Isolation**: Each feature is self-contained, allowing for independent development and scaling.
- **Service Injection**: `MultiProvider` at the root ensures services are easily accessible throughout the app.
