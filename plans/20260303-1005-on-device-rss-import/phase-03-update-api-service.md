# Phase 03: Update ApiService with /podcasts/add

## Tasks
- Open `lib/services/api_service.dart`.
- Add `Future<bool> addPodcast(String feedUrl)`:
  - Make a `POST` request to `/podcasts/add` with body `{"feedUrl": feedUrl}`.
  - Return `true` if successful (status 200/201), `false` otherwise.
- Note: This uses the existing backend API designed for the original application logic.

## Outcomes
- `ApiService` is ready to link the UI intent (Subscribe) with the actual database persistence through the Node.js backend.
