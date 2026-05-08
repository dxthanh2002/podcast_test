# Phase 3: Refactor Explore UI

## Steps
1. Open `podcast_flutter/lib/features/explore/explore_viewmodel.dart`.
2. Import `../models/podcast.dart` and `../services/api_service.dart`.
3. Change the type of `_creators` and `_filteredCreators` from `List<Creator>` to `List<Podcast>`. Rename them to `_recentPodcasts` and `_filteredPodcasts` for clarity.
4. Remove the `Creator` mock class and `MockDataService`.
5. Update `loadInitialData()` to fetch from `ApiService().getRecentPodcasts(limit: 6)`.
6. Update the `_performSearch` method to filter by the `title` instead of name/category.
7. Open `podcast_flutter/lib/features/explore/explore_screen.dart`.
8. Update `_ContentGrid` to iterate over `viewModel.filteredPodcasts` instead of `creators`.
9. Update `_CreatorGridCard` to accept a `Podcast` object instead of a `Creator`. Change references from `name` to `title` and `imageUrl` to use the `Podcast`'s `imageUrl`.
