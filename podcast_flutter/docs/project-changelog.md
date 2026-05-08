# Project Changelog

## 2026-03-03
- Wire `EpisodesScreen` to backend API (`/podcasts/:id`, `/podcasts/:id/episodes`) and remove hardcoded episode list.
- Update `MediaPlayerScreen` to load episode details from `/episodes/:id` (data only; playback still simulated).
- Normalize navigation args for Episodes/Player routes.
- Replace default counter widget test with a simple onboarding render smoke test.

