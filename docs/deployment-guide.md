# Deployment Guide

Last updated: 2026-03-19

## Backend

### Requirements
- Node.js 18+
- PostgreSQL
- Environment variables:
  - `DB_HOST`
  - `DB_PORT`
  - `DB_NAME`
  - `DB_USER`
  - `DB_PASSWORD`
  - `JWT_SECRET`
  - `PORT`

### Run Locally
```bash
cd podcast_backend
npm install
npm run dev
```

### Production Checklist
- Set strong `JWT_SECRET`
- Provision PostgreSQL and apply `src/models/schema.sql`
- Expose API over HTTPS
- Replace temporary/public tunneling URL usage
- Monitor logs for crawl/import failures

## Flutter App

### Requirements
- Flutter SDK 3.10+
- Android/iOS toolchains

### Run Locally
```bash
cd podcast_flutter
flutter pub get
flutter run
```

### Release Checklist
- Replace hardcoded API base URL with environment-aware config
- Verify permissions for storage/audio flows
- Run `flutter analyze`
- Run `flutter test`
- Validate RSS import, playback, queue, offline flows

## Operational Notes
- Current client `ApiService` points to an ngrok URL, suitable for dev only
- Keep backend and client API contracts synchronized before release
