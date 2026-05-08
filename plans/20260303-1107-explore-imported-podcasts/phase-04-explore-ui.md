# Phase 4: Refactor Explore UI

## Steps
1. Open `podcast_flutter/lib/features/explore/explore_viewmodel.dart`.
2. Import the `Podcast` model, `ApiService`, and `LocalStorageService`.
3. Rename `_creators` and `_filteredCreators` to `_recentPodcasts` and `_filteredPodcasts`, typing them as `List<Podcast>`.
4. Remove `MockDataService`.
5. In `loadInitialData()`:
   - Call `LocalStorageService().getImportedPodcastIds()`.
   - Take up to the last 6 elements (e.g. `reversed.take(6)`).
   - Use `Future.wait` to map each `id` to `ApiService().getPodcastDetails(id)`.
   - Filter out any `null` results and store in `_recentPodcasts` and `_filteredPodcasts`.
6. Update `_performSearch` and `filterByCategory` logic to work with `Podcast` objects (filtering by `title`).
7. Open `podcast_flutter/lib/features/explore/explore_screen.dart`.
8. Update `_ContentGrid` and `_CreatorGridCard` to consume the new `Podcast` models. Use `podcast.title` instead of `creator.name` and the podcast's `imageUrl`. If the backend doesn't provide a category, remove the category from the UI or handle it gracefully.
