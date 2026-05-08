# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a full-stack podcast app with:
- **Frontend**: Flutter mobile app (`podcast_flutter/`)
- **Backend**: Node.js/Express API (`podcast_backend/`)
- **Database**: PostgreSQL

## Common Commands

### Flutter Frontend

```bash
cd podcast_flutter

# Install dependencies
flutter pub get

# Run the app (with hot reload)
flutter run

# Run on specific device
flutter run -d <device_id>

# Build APK
flutter build apk

# Analyze code
flutter analyze

# Run tests
flutter test

# Generate drift database files (after schema changes)
dart run build_runner build
```

### Node.js Backend

```bash
cd podcast_backend

# Install dependencies
npm install

# Start development server (with nodemon)
npm run dev

# Start production server
npm start

# Seed database with sample data
npm run seed
```

## Architecture

### Backend (`podcast_backend/`)

**Express.js API** with the following structure:

```
src/
├── config/
│   └── database.js          # PostgreSQL connection pool singleton
├── middleware/
│   └── auth.middleware.js   # JWT token validation
├── models/
│   └── schema.sql           # Database schema definition
├── routes/
│   ├── auth.routes.js       # Device-based authentication
│   ├── podcasts.routes.js   # Podcast CRUD & search
│   └── episodes.routes.js   # Episode streaming & downloads
├── services/
│   ├── auth.service.js      # Device ID auth logic
│   ├── crawler.service.js   # RSS feed crawling
│   └── rssParser.service.js # RSS/XML parsing
└── scripts/
    └── seed.js              # Database seeding
```

**Key Architectural Patterns:**
- Database access via singleton `Database` class with connection pooling
- JWT authentication with device-based login (no passwords)
- Routes mount at `/api/*` (auth, podcasts, episodes)

**Environment Variables** (in `.env`):
- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` - PostgreSQL connection
- `JWT_SECRET` - Token signing secret
- `PORT` - Server port (default: 3000)

### Frontend (`podcast_flutter/`)

**Flutter with Provider state management** using MVVM pattern:

```
lib/
├── features/
│   ├── bottom_navigator.dart       # Main tab navigation
│   ├── explore/                    # Discover podcasts
│   ├── my_library/                 # Subscriptions & downloads
│   ├── episode/                    # Episode list screen
│   ├── podcast_player/             # Audio player screen
│   ├── search/                     # Search functionality
│   ├── setting/                    # App settings
│   └── onboard/                    # Onboarding & login
├── models/
│   ├── podcast.dart
│   ├── episode.dart
│   └── paged_response.dart
├── navigation/
│   ├── router.dart                 # Route definitions
│   └── routes.dart                 # Route constants
├── services/
│   ├── api_service.dart            # HTTP client (Dio)
│   ├── auth_service.dart           # Token management
│   ├── audio_player_service.dart   # Audio playback
│   ├── database/app_database.dart  # Local SQLite (Drift)
│   ├── local_storage_service.dart  # SharedPreferences wrapper
│   ├── rss_service.dart            # RSS parsing
│   └── youtube_download_service.dart # YouTube audio extraction
├── theme/
│   ├── colors.dart                 # App color palette
│   ├── theme_data.dart             # Theme configuration
│   └── typography.dart             # Text styles
└── widgets/                        # Shared UI components
```

**Key Architectural Patterns:**
- **State Management**: Provider + ChangeNotifier (ViewModel pattern)
- **Navigation**: Centralized `AppRouter` with `AppRoutes` constants
- **Theme**: Dark mode only (slate palette, primary blue #3B82F6)
- **Local Database**: Drift (SQLite) for offline support
- **HTTP Client**: Dio with auth interceptor for JWT tokens

**Route Structure:**
- `/navigator` - Main app with bottom tabs
- `/explore` - Featured podcasts & categories
- `/myLibrary` - User's subscriptions
- `/search` - Podcast search
- `/setting` - App settings
- `/episodes` - Episode list (arg: podcastId)
- `/mediaPlayer` - Audio player (arg: episodeId or localAudioData)
- `/login` - Device authentication

**API Base URL Configuration:**
- Android Emulator: `http://10.0.2.2:3000/api`
- iOS Simulator/Desktop: `http://localhost:3000/api`

## Database Schema

**PostgreSQL** with tables:
- `podcasts` - Podcast metadata, feed URL, categories
- `episodes` - Episode data, audio URL, duration
- `users` - Device-based user accounts
- `sessions` - JWT token storage with expiration

Run `npm run seed` to populate with sample data.

## Testing

- **Flutter**: `flutter test` (tests in `test/` directory)
- **Backend**: No test suite currently configured

## Development Notes

1. **Audio Playback**: Uses `just_audio` package with local file caching
2. **YouTube Downloads**: Integrated via `youtube_explode_dart` for audio extraction
3. **RSS Parsing**: Both backend (Node rss-parser) and frontend (dart_rss) parse feeds
4. **Security**: `flutter_secure_storage` for token storage on device
5. **Permissions**: Storage and audio permissions required for downloads
