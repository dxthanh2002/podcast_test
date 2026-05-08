# Phase 3: Update ApiService

## Steps
1. Open `podcast_flutter/lib/services/api_service.dart`.
2. Ensure `import '../models/podcast.dart';` is added.
3. Add a new async method `Future<List<Podcast>> getRecentPodcasts({int limit = 6})`.
4. The method should make a GET request to `/podcasts?sort=recent&limit=$limit`.
5. Map the resulting JSON `data` array back to a `List<Podcast>`. Handle network exceptions and return an empty list on failure.
