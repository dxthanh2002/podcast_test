import 'package:flutter/material.dart';
import 'dart:async';

import '../../navigation/routes.dart';
import '../../models/podcast.dart';
import '../../services/api_service.dart';
import '../../services/local_storage_service.dart';

// ================ VIEWMODEL ================
class ExploreViewModel extends ChangeNotifier {
  // Regular fields for state
  List<Podcast> _recentPodcasts = [];
  List<Podcast> _filteredPodcasts = [];
  List<Map<String, String>> _categories = [];
  Map<String, dynamic> _featuredContent = {};
  bool _isLoading = false;

  // Keep regular fields for non-reactive state
  final Set<String> _selectedIds = {};
  Timer? _debounceTimer;
  final TextEditingController searchController = TextEditingController();

  // Regular getters
  List<Podcast> get creators =>
      _filteredPodcasts; // keeping original getter name to avoid screen changes if possible, but let's change it later
  List<Podcast> get filteredPodcasts => _filteredPodcasts;
  List<Map<String, String>> get categories => _categories;
  Map<String, dynamic> get featuredContent => _featuredContent;
  bool get isLoading => _isLoading;
  Set<String> get selectedIds => _selectedIds;

  // Constructor with listeners
  ExploreViewModel() {
    // Add controller listeners
    searchController.addListener(_onSearchChanged);
    loadInitialData();
  }

  // Methods update fields directly and call notifyListeners()
  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Get imported IDs locally
      final localIds = await LocalStorageService().getImportedPodcastIds();

      // 2. Take the last 6 (most recently imported)
      final recentIds = localIds.reversed.take(6).toList();

      // 3. Fetch details
      final fetchFutures = recentIds.map(
        (id) => ApiService().getPodcastDetails(id),
      );
      final results = await Future.wait(fetchFutures);

      // filter out nulls
      _recentPodcasts = results
          .where((p) => p != null)
          .cast<Podcast>()
          .toList();
      _filteredPodcasts = List.from(_recentPodcasts);
    } catch (e) {
      debugPrint('Error loading recent podcasts: $e');
    }

    // Mock categories & featured
    _categories = [
      {'icon': 'filter_vintage', 'name': 'Calm'},
      {'icon': 'bolt', 'name': 'Focus'},
      {'icon': 'auto_stories', 'name': 'Stories'},
      {'icon': 'music_note', 'name': 'Music'},
      {'icon': 'nature', 'name': 'Nature'},
      {'icon': 'self_improvement', 'name': 'Meditation'},
    ];
    _featuredContent = {
      'title': 'The Daily Focus',
      'subtitle': 'Deep work soundscapes curated for your morning flow.',
      'imageUrl':
          'https://lh3.googleusercontent.com/aida-public/AB6AXuCKo7GL2wH5VqiVwLH3Qidu40BO8UDc2tOZELl5TkzMMhfwf-EQIE7ZVSX5EMhtHb2NIdWXhS7DrkG-M4mQjkpGF3pg9PuLdby3JUBdpa7uF4qdKU_YN_s3iz0P06diognnKydVaPJSFMiyyz8tWDCPKhStlC3J4GpWPYWuuEbh-MS2q2lX9dnu76X-go4Bi2Pemkn7P-A7LF84A2L6KE8RX7Irq0535W1UnAWEuu_SmVQt2pPsDHjQUSRhDVEfsPe3CKKBzAgYllc',
    };

    _isLoading = false;
    notifyListeners();
  }

  // Action method for search
  void _onSearchChanged() {
    // Debounce search
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performSearch(searchController.text);
    });
  }

  void _performSearch(String query) {
    if (query.isEmpty) {
      _filteredPodcasts = List.from(_recentPodcasts);
    } else {
      _filteredPodcasts = _recentPodcasts
          .where(
            (podcast) =>
                podcast.title.toLowerCase().contains(query.toLowerCase()) ||
                podcast.author.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    }
    notifyListeners();
  }

  // Action method for selecting items
  void onShowEpisodes(BuildContext context, int podcastId) {
    Navigator.pushNamed(
      context,
      AppRoutes.episodes,
      arguments: podcastId,
    );
  }

  // Action method for category filter
  void filterByCategory(String category) {
    // For now, since we don't have categories in our simple Podcast model,
    // we just reset the filter or mock it.
    if (category.isEmpty) {
      _filteredPodcasts = List.from(_recentPodcasts);
    } else {
      // Mock filtering or do nothing since actual imported podcasts might not map directly
      _filteredPodcasts = List.from(_recentPodcasts);
    }
    notifyListeners();
  }

  // Action method for loading more (infinite scroll)
  Future<void> loadMore() async {
    // Implementation not needed for simple recent logic since we only hold 6.
  }

  @override
  void dispose() {
    // Cancel timers
    _debounceTimer?.cancel();

    // Remove controller listeners
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();

    super.dispose();
  }
}
