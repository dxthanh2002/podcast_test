# Podcast Flutter — Project Overview & PDR

Last updated: 2026-03-12
Owner: docs-manager

## Overview
Podcast Flutter is a comprehensive mobile application for discovering, managing, and listening to podcasts. It employs a robust MVVM architecture with Provider for state management, offering a high-performance playback engine and an immersive ambient UI.

- Platform: Flutter (Material 3), Android/iOS
- State management: Provider + ChangeNotifier (MVVM)
- Navigation: AppRouter with onGenerateRoute
- Theming: Material 3, Dark mode, dynamic palette generation

## Goals
- Deliver a premium podcast listening experience with advanced playback features.
- Provide a scalable architecture that separates UI, business logic, and infrastructure.
- Enable discovery through multiple channels (RSS, direct URL, YouTube extraction).
- Ensure smooth performance with efficient data management and persistence.

## Current Scope
- **Episode Management**: Search, stream, and manage podcast episodes.
- **Advanced Playback**: Background-capable audio engine using `just_audio`.
- **Explore & Search**: Featured content, category discovery, and multi-source search (RSS/URL/Local).
- **Ambient UI**: Responsive player interface with dynamic color generation from album art.
- **Queue Management**: Dedicated service for managing playback order and state.
- **Onboarding**: Integrated setup and initialization sequence.
- **Floating Bubble Overlay**: Global shortcut and status indicator accessible across the app.
- **Local Persistence**: Caching of subscriptions, progress, and downloaded content.

## Out of Scope
- Collaborative listening / Social features.
- Live streaming or real-time broadcasts.
- Advanced creator studio tools.

## Non-Functional Requirements
- **Fluid UI**: Maintain 60fps even during complex animations or list scrolling.
- **Reliability**: Robust playback handling with automatic state recovery.
- **Efficiency**: Optimized memory usage and battery-friendly background operations.
- **Security**: Secure storage for user tokens and sensitive data.

## Architecture Summary
- **UI (Features)**: Screen-specific widgets consuming ViewModels.
- **ViewModels**: Business logic layers exposing observable state.
- **Services (Infrastructure)**: Singleton instances for cross-cutting concerns (API, Audio, Auth, Queue).
- **Theme System**: Material 3 implementation with custom typography and adaptive palettes.

## Product Development Requirements (PDR)

### Functional Requirements
1) Explore & Search
- Discover featured content and trending podcasts.
- Search across RSS feeds, direct URLs, and local metadata.
- YouTube audio extraction for expanded content access.

2) Playback & Queue
- High-fidelity audio playback with background support.
- Dynamic queue management (add/remove/reorder).
- Ambient UI with palette-derived backgrounds.

3) My Library
- Unified view for subscriptions and offline downloads.
- Progress tracking for ongoing episodes.
- Automated download management based on user settings.

4) Floating Bubble Overlay
- Persistent shortcut for quick player access and status updates.

### Non-Functional Requirements
- Consistent dark theme across all platforms.
- Low-latency response to user interactions.
- Graceful handling of network connectivity changes.

### Constraints
- Flutter SDK: ^3.10.4
- Dependencies: `provider`, `just_audio`, `dio`, `flutter_secure_storage`.
- Strict adherence to Material 3 design guidelines.

### Acceptance Criteria
- Seamless transition between online and offline states.
- Accurate syncing of playback progress across sessions.
- Reliable background playback without system suspension.
- Intuitive and responsive search experience.

### Success Metrics
- 0 analyzer errors and consistent test coverage.
- Positive user feedback on playback reliability and UI aesthetics.
- Performance benchmarks meeting target frame rates.

## Dependencies
- `just_audio`: Core playback engine.
- `dio`: Networking and API communication.
- `flutter_secure_storage`: Secure local data.
- `palette_generator`: For ambient UI colors.
