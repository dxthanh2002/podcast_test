# Podcast Flutter

A modern Flutter mobile app for discovering, managing, and listening to podcasts. Features a robust MVVM architecture, advanced playback engine, and ambient UI.

## Key Features
- **Episode Management**: Search, stream, and download episodes from RSS or YouTube.
- **Advanced Player**: Ambient UI with dynamic palette generation and sleek controls.
- **Explore & Search**: Discover content via RSS, URL, or local search.
- **Smart Queue**: Manage playback sequence with a dedicated Queue service.
- **Floating Bubble Overlay**: Global shortcut and status overlay for quick access.
- **Onboarding**: Seamless initialization and setup sequence.

## Tech Stack
- **Architecture**: MVVM (Screen-ViewModel) powered by `Provider`.
- **Networking**: `Dio` with singleton wrapper and auth interceptors.
- **Playback**: `just_audio` for high-performance session management.
- **Storage**: `FlutterSecureStorage` for tokens and `LocalStorageService` for persistence.
- **UI**: Material 3, Dark mode, Sliver-based scrolling, Liquid Tab Bar.
- **Tools**: Palette generator for adaptive UI colors.

## Getting Started
1. Prereqs: Flutter SDK 3.10+, Android/iOS tooling
2. Install deps:
   ```bash
   flutter pub get
   ```
3. Run:
   ```bash
   flutter run
   ```

## Folder Structure (lib)
```
lib/
├── features/          # Feature-based MVVM modules
│   ├── episode/       # Episode details and management
│   ├── explore/       # Discovery and featured content
│   ├── my_library/    # Subscriptions and downloads
│   ├── onboard/       # App initialization flows
│   ├── podcast_player/# Advanced player with ambient UI
│   ├── queue/         # Playback queue management
│   ├── search/        # RSS/URL/Local search
│   └── setting/       # User preferences and account
├── services/          # Core infrastructure and business logic
│   ├── api_service.dart     # Dio wrapper with auth
│   ├── audio_player_service.dart # just_audio management
│   ├── youtube_download_service.dart # YT extraction
│   └── ...            # AuthService, QueueService, etc.
├── widgets/           # Shared UI components (FloatingBubble, etc.)
└── theme/             # Material 3 dark theme & typography
```

## Architecture
- **ViewModels**: Extend `ChangeNotifier`, exposing state and actions.
- **Services**: Singletons for cross-cutting concerns (Audio, API, Auth).
- **Navigation**: Centralized `AppRouter` using `onGenerateRoute`.
- **Theme**: Unified Material 3 system with custom typography and adaptive palettes.

## Roadmap & Docs
- Detailed Roadmap: [docs/project-roadmap.md](./docs/project-roadmap.md)
- Architecture Deep Dive: [docs/system-architecture.md](./docs/system-architecture.md)
- Code Standards: [docs/code-standards.md](./docs/code-standards.md)

## License
TBD.
