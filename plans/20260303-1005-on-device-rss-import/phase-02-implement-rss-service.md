# Phase 02: Implement RssService

## Tasks
- Create `lib/services/rss_service.dart`.
- The service should be a singleton (or provided via locator) that uses `Dio` to fetch the raw content from an RSS URL.
- Implement `Future<PodcastPreview?> fetchAndParseFeed(String url)`:
  - Call `dio.get(url, options: Options(responseType: ResponseType.plain))`.
  - Pass the result to `RssFeed.parse(response.data)`.
  - Extract the first `channel` (title, description, image, items count).
  - Return a mapped `PodcastPreview` object.
- If it fails, log the error and catch it gracefully so the UI can show "Invalid RSS link".

## Outcomes
- A robust, testable service that parses an RSS XML string into a usable model for the UI.
