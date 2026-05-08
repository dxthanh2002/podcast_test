# Implementation Plan: Explore Screen - 6 Recent Podcasts

**Date**: 2026-03-03

## Goal Description
The purpose of this feature is to replace the hardcoded mock data on the Explore screen with the 6 most recently added podcasts from the API.

## Requirements constraints
- Do **not** modify the backend API.
- Use the returned data from `GET /api/podcasts` and the `id` field to sort podcasts. Higher ID = more recently added.

## User Review Required
> [!NOTE]
> This plan proposes fetching a larger page of podcasts (e.g. limit=100) and sorting them locally on the device by `id` descending to get the 6 most recent, avoiding backend modifications.

## Proposed Changes

### Frontend Components

#### [NEW] d:\Flutter\PODCAST\podcast_flutter\lib\models\podcast.dart
- Create the overarching `Podcast` model with properties: `id, title, author, imageUrl, episodeCount`.
- Provide a `Podcast.fromJson` factory method.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\services\api_service.dart
- Implement `Future<List<Podcast>> getRecentPodcasts({int limit = 6, int fetchLimit = 100})` to call `GET /api/podcasts?limit=$fetchLimit`.
- Sort the returned list by `id` descending.
- Take the first `max(limit, length)` items.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\features\explore\explore_viewmodel.dart
- Remove `MockDataService.getMockCreators()` and the `Creator` mock class.
- Import the new `Podcast` model and `ApiService`.
- Change `_creators` and `_filteredCreators` type to `List<Podcast>`.
- In `loadInitialData()`, call `ApiService().getRecentPodcasts(limit: 6)` instead of mock data.

#### [MODIFY] d:\Flutter\PODCAST\podcast_flutter\lib\features\explore\explore_screen.dart
- Update `_CreatorGridCard` to expect a `Podcast` object instead of a `Creator` object.
- Change `creator.name` to `podcast.title`.

## Verification Plan

### Automated Tests
- Run `flutter analyze` and `flutter test` in `podcast_flutter` to ensure no UI/ViewModel bindings are broken.

### Manual Verification
1. Ensure the Node.js backend server is running locally.
2. Launch the Flutter app and navigate to the Explore tab.
3. Observe the "HANDPICKED" section. It should display up to 6 real podcasts fetched from the API, sorted by newest ID first.
