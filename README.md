# PODCAST

Full-stack podcast app gồm Flutter mobile client và Node.js/Express API.

## Workspace Layout
- `podcast_flutter/`: app Flutter cho khám phá podcast, import RSS/URL, phát audio, queue, download offline
- `podcast_backend/`: API Express + PostgreSQL cho auth, podcasts, episodes, RSS crawl/import
- `docs/`: tài liệu gốc của toàn workspace
- `plans/`: kế hoạch implementation theo từng task

## Current Architecture
- Frontend: Flutter + Provider + ChangeNotifier theo feature-first MVVM
- Backend: Express 5 + PostgreSQL + JWT device auth
- Persistence:
  - PostgreSQL cho podcasts, episodes, users, sessions
  - Drift/SQLite + local storage phía client cho offline/cache/state cục bộ
- Playback: `just_audio`

## Main User Flows
1. App boot qua `AppService`, quyết định onboarding hay vào app chính
2. User khám phá/search/import podcast
3. App gọi API để lấy podcast/episode hoặc parse RSS/local import
4. Player phát audio, queue điều khiển thứ tự phát, download hỗ trợ offline

## Run

### Flutter
```bash
cd podcast_flutter
flutter pub get
flutter run
```

### Backend
```bash
cd podcast_backend
npm install
npm run dev
```

## Important Commands
- Flutter analyze: `cd podcast_flutter && flutter analyze`
- Flutter test: `cd podcast_flutter && flutter test`
- Backend start: `cd podcast_backend && npm start`

## Documentation
- [Project overview](docs/project-overview-pdr.md)
- [Codebase summary](docs/codebase-summary.md)
- [Code standards](docs/code-standards.md)
- [System architecture](docs/system-architecture.md)
- [Project roadmap](docs/project-roadmap.md)
- [Deployment guide](docs/deployment-guide.md)
- [Design guidelines](docs/design-guidelines.md)

## Current Constraints
- Root `README.md` and `docs/` are now the documentation source of truth for this workspace.
- Existing docs under subprojects may lag behind root docs.
