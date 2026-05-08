# Implementation Plan: Explore Screen - Locally Imported Podcasts

**Date**: 2026-03-03

## Goal Description
The purpose of this feature is to replace the hardcoded mock data on the Explore screen with the podcasts that the user has recently imported via the Add RSS flow on their device.

## Requirements constraints
- Do **not** modify the backend API.
- Save the `id` of the podcast returned by `POST /podcasts/add` locally on the device.
- The Explore page should fetch the specific podcast details for these locally saved IDs to display the 6 most recent ones.

## Proposed Changes

### Frontend Components

#### [NEW] d:\Flutter\PODCAST\podcast_flutter\lib\models\podcast.dart
- Create the `Podcast` model with properties: `id, title, author, imageUrl, episodeCount`.
- Provide a `Podcast.fromJson` factory method.

#### [NEW] d:\Flutter\PODCAST\podcast_flutter\lib\services\local_storage_service.dart
- Create a `LocalStorageService` (singleton) using `flutter_secure_storage`.
- Implement `Future<void> addImportedPodcastId(int id)`: reads existing list, appends new ID, saves back as JSON string.
- Implement `Future<List<int>> getImportedPodcastIds()`: returns the list of IDs.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\services\api_service.dart
- Update `addPodcast(String feedUrl)` to return `Future<int?>` (the inserted ID from the backend).
- Add `Future<Podcast?> getPodcastDetails(int id)` to call `GET /api/podcasts/$id` and parse the standard response.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\features\search\modals\rss_modal.dart
- Upon successful `addPodcast`, take the returned `id` and save it via `LocalStorageService().addImportedPodcastId(id)`.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\features\explore\explore_viewmodel.dart
- Remove `MockDataService.getMockCreators()` and the `Creator` class.
- Import `Podcast` model. Change `_creators` and `_filteredCreators` to `List<Podcast>`.
- In `loadInitialData()`:
  - Call `LocalStorageService().getImportedPodcastIds()`.
  - Take the last 6 IDs (most recently imported).
  - Use `Future.wait` and `ApiService().getPodcastDetails(id)` to fetch details.
  - Render these in the grid.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\features\explore\explore_screen.dart
- Update `_CreatorGridCard` to expect a `Podcast` object instead of a `Creator`.
- Change `creator.name` to `podcast.title` and `creator.imageUrl` to `podcast.imageUrl`.

## Verification Plan

### Automated Tests
- Run `flutter analyze` and `flutter test` to ensure no syntax/structural breaking changes.

### Manual Verification
1. Launch the Flutter app locally.
2. Go to Search tab -> Add RSS Link.
3. Import a valid RSS podcast (e.g., `https://feeds.npr.org/500005/podcast.xml`).
4. Go to Explore tab. The "HANDPICKED" section should now show your newly imported podcast.
5. Restart the app. The Explore tab should still show the podcast (persisted locally).
