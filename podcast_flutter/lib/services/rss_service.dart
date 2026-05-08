import 'package:dio/dio.dart';
import 'package:dart_rss/dart_rss.dart';
import 'package:flutter/foundation.dart';
import '../features/search/modals/rss_modal.dart';

class RssService {
  static final RssService _instance = RssService._internal();

  factory RssService() {
    return _instance;
  }

  RssService._internal();

  /// Fetches and parses an RSS or Atom feed from the given URL.
  Future<PodcastPreview?> fetchAndParseFeed(String url) async {
    try {
      // Use the existing Dio instance from ApiService if it has one, or create a new one.
      // For fetching external RSS feeds, it's safer to use a new Dio instance without the app's base URL and interceptors.
      final dio = Dio();

      final response = await dio.get(
        url,
        options: Options(responseType: ResponseType.plain),
      );

      final xmlString = response.data.toString();

      // Try parsing as RSS first
      try {
        final rssFeed = RssFeed.parse(xmlString);
        return _mapRssToPreview(rssFeed);
      } catch (e) {
        // If RSS fails, try Atom
        try {
          final atomFeed = AtomFeed.parse(xmlString);
          return _mapAtomToPreview(atomFeed);
        } catch (e2) {
          debugPrint('Failed to parse as RSS and Atom: $e \n $e2');
          return null;
        }
      }
    } catch (e) {
      debugPrint('Error fetching RSS feed: $e');
      return null;
    }
  }

  PodcastPreview _mapRssToPreview(RssFeed feed) {
    return PodcastPreview(
      title: feed.title ?? 'Unknown Title',
      creator: feed.author ?? feed.itunes?.author ?? 'Unknown Creator',
      description:
          feed.description ??
          feed.itunes?.summary ??
          'No description available.',
      episodeCount: feed.items.length,
      frequency: feed.items.isNotEmpty
          ? _estimateFrequency(feed.items)
          : 'Unknown',
      artworkUrl: feed.image?.url ?? feed.itunes?.image?.href ?? '',
    );
  }

  PodcastPreview _mapAtomToPreview(AtomFeed feed) {
    return PodcastPreview(
      title: feed.title ?? 'Unknown Title',
      creator: feed.authors.isNotEmpty
          ? feed.authors.first.name ?? 'Unknown'
          : 'Unknown Creator',
      description: feed.subtitle ?? 'No description available.',
      episodeCount: feed.items.length,
      frequency: feed.items.isNotEmpty
          ? _estimateFrequencyFromAtom(feed.items)
          : 'Unknown',
      artworkUrl: feed.logo ?? feed.icon ?? '',
    );
  }

  String _estimateFrequency(List<RssItem> items) {
    // A simple heuristic for frequency based on the last few items (Optional)
    return 'Updated Recently';
  }

  String _estimateFrequencyFromAtom(List<AtomItem> items) {
    return 'Updated Recently';
  }
}
