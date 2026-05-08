# Podcast Flutter Project Context

This project is a modern Podcast application built with Flutter, focusing on a clean UI/UX and a scalable architecture.

## Project Overview

- **Core Technology:** Flutter (Dart)
- **Architecture:** Feature-based architecture with a Screen-ViewModel pattern.
- **State Management:** `Provider` (using `ChangeNotifier` and `Consumer`).
- **Theming:** Custom theme data with dark mode support, utilizing Material 3.
- **Navigation:** Centralized routing in `lib/navigation/` using `onGenerateRoute`.

## Directory Structure

- `lib/features/`: Contains the main application features (Explore, My Library, Settings, etc.). Each feature typically includes a Screen and a ViewModel.
- `lib/navigation/`: Routing logic and route definitions.
- `lib/services/`: Core application services (e.g., `AppService` for global state like theme and onboarding).
- `lib/theme/`: UI styling, including colors, typography, and theme definitions.
- `assets/`: (Placeholder) For images, fonts, and other static files.

## Development Workflows

### Building and Running
- **Install dependencies:** `flutter pub get`
- **Run the app:** `flutter run`
- **Run tests:** `flutter test`
- **Build APK/IPA:** `flutter build apk` or `flutter build ios`

### Coding Conventions
- **State Management:** Use `Provider` and `ChangeNotifier` for reactive state.
- **UI Components:** Prefer breaking down large screens into smaller, private widgets (prefixed with `_`) within the same file or a dedicated `widgets/` folder.
- **Logic Separation:** Business logic and data fetching should reside in the `ViewModel`, keeping `Screen` widgets focused on UI.
- **Naming:** Follow standard Dart/Flutter naming conventions (PascalCase for classes, camelCase for variables/functions).

## Current Status
- Basic structure is implemented.
- Mock data is used for the Explore feature.
- Dark theme support is partially integrated via `AppService`.
- Bottom navigation is functional.
