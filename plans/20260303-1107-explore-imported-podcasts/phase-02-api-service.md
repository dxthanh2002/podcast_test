# Phase 2: Update ApiService

## Steps
1. Open `podcast_flutter/lib/services/api_service.dart`.
2. Modify `addPodcast` to return `Future<int?>`. Parse the response body for `id`. If the call is successful, return the `id`, otherwise return `null`.
3. Add a new method `Future<Podcast?> getPodcastDetails(int id)`.
4. Make a `GET` request to `/podcasts/$id`.
5. If successful, map the response using `Podcast.fromJson` and return it. Handle exceptions and return `null` on failure.
