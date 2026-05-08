# Phase 04: Update UI Modal Logic

## Tasks
- Open `lib/features/search/modals/rss_modal.dart`.
- Remove the `Future.delayed` fake parsing logic from `initState`.
- Link the text input to trigger `RssService.fetchAndParseFeed` (ideally with a small debounce or manual "Detect" button if the current UI allows, but the UI has auto-detecting state).
- Use `setState` to transition between `_isDetecting` and updating `_previewData`.
- Use a `SnackBar` to display an error if the RSS feed is invalid or cannot be fetched.
- Update `_FooterButtons` "Subscribe" action to call `ApiService().addPodcast(rssUrl)`, wait for the response, and then close the modal via `Navigator.pop(context, preview)`.

## Outcomes
- A seamless UI experience that detects the RSS link, shows real parsed data, and successfully persists it via the backend without any intermediate backend "preview" route.
