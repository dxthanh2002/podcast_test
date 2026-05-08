import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/episode.dart';
import '../../models/podcast.dart';
import '../../navigation/routes.dart';
import '../../services/api_service.dart';
import '../../services/podcast_download_service.dart';

// ==================== VIEWMODEL ====================
class EpisodesViewModel extends ChangeNotifier {
  final int podcastId;
  final PodcastDownloadService _downloadService = PodcastDownloadService();

  // Regular fields for state
  Podcast? _podcast;
  List<Episode> _episodes = [];
  final List<Episode> _allEpisodes = [];
  final Set<int> _selectedIds = {};
  final Set<int> _downloadedIds = {};
  bool _isInitialized = false;
  int _nextPage = 1;
  final int _limit = 20;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  String _searchQuery = '';
  String _currentFilter = 'Latest';
  bool _isSubscribed = false;
  bool _notificationsEnabled = false;
  bool _isSelectionMode = false;
  bool _isSearchOpen = false;

  // Controller and Timer
  final TextEditingController searchController = TextEditingController();
  Timer? _debounceTimer;

  // Getters
  List<Episode> get episodes => _episodes;
  String get podcastTitle => _podcast?.title ?? '';
  String get podcastAuthor => _podcast?.author ?? '';
  String get podcastDescription => _podcast?.description ?? '';
  String get podcastImageUrl => _podcast?.imageUrl ?? '';
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  String get searchQuery => _searchQuery;
  String get currentFilter => _currentFilter;
  bool get isSubscribed => _isSubscribed;
  bool get notificationsEnabled => _notificationsEnabled;
  bool get isSelectionMode => _isSelectionMode;
  bool get isSearchOpen => _isSearchOpen;
  int get selectedCount => _selectedIds.length;
  Podcast? get podcast => _podcast;
  PodcastDownloadService get downloadService => _downloadService;

  EpisodesViewModel({required this.podcastId}) {
    searchController.addListener(_onSearchChanged);
    _downloadService.addListener(notifyListeners);
  }

  Future<void> init() async {
    if (_isInitialized) return;
    _isInitialized = true;

    _isLoading = true;
    notifyListeners();

    try {
      _podcast = await ApiService().getPodcastDetails(podcastId);
      await _loadEpisodesPage(reset: true);
      await _checkDownloadedEpisodes();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _checkDownloadedEpisodes() async {
    for (final episode in _allEpisodes) {
      if (await _downloadService.isEpisodeDownloaded(episode.id)) {
        _downloadedIds.add(episode.id);
      } else {
        _downloadedIds.remove(episode.id);
      }
    }
    notifyListeners();
  }

  Future<void> _loadEpisodesPage({bool reset = false}) async {
    if (reset) {
      _nextPage = 1;
      _hasMore = true;
      _episodes.clear();
      _allEpisodes.clear();
    }

    if (!_hasMore || _isLoadingMore) return;

    _isLoadingMore = !reset;
    notifyListeners();

    try {
      final response = await ApiService().getPodcastEpisodes(
        podcastId,
        page: _nextPage,
        limit: _limit,
      );

      if (response == null) {
        _hasMore = false;
        return;
      }

      if (response.data.isEmpty) {
        _hasMore = false;
        return;
      }

      _allEpisodes.addAll(response.data);
      _nextPage = response.page + 1;
      _hasMore = response.page < response.pages;

      _applyFilters();
      // Only check for downloaded episodes for the new ones, though _checkDownloadedEpisodes checks all.
      await _checkDownloadedEpisodes();
    } catch (e) {
      debugPrint('Error loading episodes: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  void _applyFilters() {
    var filtered = List<Episode>.from(_allEpisodes);

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (e) =>
                e.title.toLowerCase().contains(query) ||
                e.description.toLowerCase().contains(query),
          )
          .toList();
    }

    switch (_currentFilter) {
      case 'Latest':
        filtered.sort((a, b) {
          final aDate = a.publishDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.publishDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
      case 'Duration':
        filtered.sort(
          (a, b) => _parseDurationSeconds(
            a.duration,
          ).compareTo(_parseDurationSeconds(b.duration)),
        );
        break;
      case 'Popular':
        // Backend doesn't provide play count yet.
        filtered.sort((a, b) {
          final aDate = a.publishDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.publishDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
        break;
    }

    _episodes = filtered;
  }

  int _parseDurationSeconds(String raw) {
    final value = raw.trim();
    if (value.isEmpty) return 0;

    final asInt = int.tryParse(value);
    if (asInt != null) return asInt;

    if (value.contains(':')) {
      final parts = value.split(':').map((p) => int.tryParse(p) ?? 0).toList();
      if (parts.length == 3) return parts[0] * 3600 + parts[1] * 60 + parts[2];
      if (parts.length == 2) return parts[0] * 60 + parts[1];
      if (parts.length == 1) return parts[0];
    }

    final hours = RegExp(r'(\d+)\s*h').firstMatch(value)?.group(1);
    final minutes = RegExp(r'(\d+)\s*m').firstMatch(value)?.group(1);
    final seconds = RegExp(r'(\d+)\s*s').firstMatch(value)?.group(1);

    final h = int.tryParse(hours ?? '') ?? 0;
    final m = int.tryParse(minutes ?? '') ?? 0;
    final s = int.tryParse(seconds ?? '') ?? 0;
    return h * 3600 + m * 60 + s;
  }

  void loadMoreEpisodes() {
    if (!_hasMore || _isLoadingMore) return;
    _loadEpisodesPage();
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _searchQuery = searchController.text;
      _applyFilters();
      notifyListeners();
    });
  }

  void clearSearch() {
    searchController.clear();
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  void openSearch() {
    if (_isSearchOpen) return;
    _isSearchOpen = true;
    notifyListeners();
  }

  void closeSearch() {
    if (!_isSearchOpen && _searchQuery.isEmpty) return;
    _isSearchOpen = false;
    clearSearch();
  }

  void showFilterOptions(BuildContext context) {
    const filters = ['Latest', 'Popular', 'Duration'];
    final currentIndex = filters.indexOf(_currentFilter);
    final next = filters[(currentIndex + 1) % filters.length];

    if (next == 'Popular') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Popular chưa hỗ trợ')));
      _currentFilter = 'Popular';
    } else {
      _currentFilter = next;
    }

    _applyFilters();
    notifyListeners();
  }

  void toggleSubscribe() {
    _isSubscribed = !_isSubscribed;
    notifyListeners();
  }

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
  }

  void toggleSelectionMode() {
    _isSelectionMode = !_isSelectionMode;
    if (!_isSelectionMode) {
      _selectedIds.clear();
    }
    notifyListeners();
  }

  void enterSelectionMode(int episodeId) {
    if (!_isSelectionMode) {
      _isSelectionMode = true;
      _selectedIds.add(episodeId);
      notifyListeners();
    }
  }

  void toggleEpisodeSelection(BuildContext context, int episodeId) {
    Navigator.pushNamed(context, AppRoutes.mediaPlayer, arguments: episodeId);
  }

  bool isSelected(int episodeId) => _selectedIds.contains(episodeId);

  void clearSelection() {
    _selectedIds.clear();
    _isSelectionMode = false;
    notifyListeners();
  }

  void playEpisode(BuildContext context, int episodeId) {
    Navigator.pushNamed(context, AppRoutes.mediaPlayer, arguments: episodeId);
  }

  void showEpisodeOptions(Episode episode) {
    // Show options bottom sheet
    debugPrint('Show options for: ${episode.title}');
  }

  void playLatestEpisode(BuildContext context) {
    if (_episodes.isNotEmpty) {
      Navigator.pushNamed(
        context,
        AppRoutes.mediaPlayer,
        arguments: _episodes.first.id,
      );
    }
  }

  // --- Download Methods ---

  Future<void> downloadEpisode(Episode episode) async {
    if (_podcast == null) return;
    await _downloadService.downloadEpisode(episode, _podcast!);
    await _checkDownloadedEpisodes();
  }

  Future<void> downloadAll() async {
    if (_podcast == null || _episodes.isEmpty) return;
    await _downloadService.downloadAllEpisodes(_episodes, _podcast!);
    await _checkDownloadedEpisodes();
  }

  bool isDownloadedSync(int episodeId) => _downloadedIds.contains(episodeId);

  Future<bool> isDownloaded(int episodeId) async {
    return await _downloadService.isEpisodeDownloaded(episodeId);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _downloadService.removeListener(notifyListeners);
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }
}
