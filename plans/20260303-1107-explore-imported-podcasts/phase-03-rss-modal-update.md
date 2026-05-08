# Phase 3: Update RSS Modal

## Steps
1. Open `podcast_flutter/lib/features/search/modals/rss_modal.dart`.
2. In the `_FooterButtons` widget (which handles the "Subscribe" logic), find the call to `ApiService().addPodcast`.
3. Change it to capture the returned `id`.
4. If `id != null`, call `await LocalStorageService().addImportedPodcastId(id)`.
5. This ensures the newly imported podcast is instantly saved to the device's list of imported podcasts.
