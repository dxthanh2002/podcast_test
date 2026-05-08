# Phase 2: Update ApiService

## Steps
1. Open `podcast_flutter/lib/services/api_service.dart`.
2. Ensure `import '../models/podcast.dart';` is added.
3. Add a new async method `Future<List<Podcast>> getRecentPodcasts({int limit = 6, int fetchLimit = 100})`.
4. The method should make a GET request to `/podcasts?limit=$fetchLimit`.
5. Map the resulting JSON `data` array back to a `List<Podcast>`.
6. Sort the list descending by `id` (e.g. `a.id.compareTo(b.id)` inverted).
7. Return the sublist of the first `limit` items, being careful not to exceed the length of the list. Handle network exceptions and return an empty list on failure.
