# Phase 1: Models and Local Storage

## Steps
1. Create `podcast_flutter/lib/models/podcast.dart`.
2. Define the `Podcast` class and `fromJson`.
3. Create `podcast_flutter/lib/services/local_storage_service.dart`.
4. Use `flutter_secure_storage` to save a JSON-encoded list of integer IDs under the key `imported_podcast_ids`.
5. Expose `addImportedPodcastId(int id)` to append an ID.
6. Expose `getImportedPodcastIds()` to retrieve them.
