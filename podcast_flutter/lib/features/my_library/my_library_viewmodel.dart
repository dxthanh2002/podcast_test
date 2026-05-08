import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import '../../services/local_storage_service.dart';
import '../../services/api_service.dart';
import '../../services/database/app_database.dart';

import '../../models/podcast.dart' as api_model;

// ================ MOCK DATA MODELS REMOVED ================
class Podcast {
  final String id;
  final String title;
  final String author;
  final String imageUrl;
  final bool isNew;
  final DateTime? lastPlayed;
  double? progress;

  Podcast({
    required this.id,
    required this.title,
    required this.author,
    required this.imageUrl,
    this.isNew = false,
    this.lastPlayed,
    this.progress,
  });
}

class Episode {
  final String id;
  final String title;
  final String podcastTitle;
  final String podcastAuthor;
  final String imageUrl;
  final String duration;
  final String fileSize;
  double progress;
  bool isCompleted;
  final DateTime publishedDate;

  Episode({
    required this.id,
    required this.title,
    required this.podcastTitle,
    required this.podcastAuthor,
    required this.imageUrl,
    required this.duration,
    required this.fileSize,
    this.progress = 0.0,
    this.isCompleted = false,
    required this.publishedDate,
  });
}

enum LibraryTab { subscriptions, downloads, local }

// ================ VIEWMODEL ================
class MyLibraryViewModel extends ChangeNotifier {
  // State fields
  List<Podcast> _subscriptions = [];
  List<Episode> _recentEpisodes = [];
  List<Map<String, dynamic>> _localAudioFiles = [];
  List<YtDownload> _ytDownloads = [];
  List<DownloadedPodcast> _downloadedPodcasts = [];
  bool _isLoading = false;
  LibraryTab _currentTab = LibraryTab.subscriptions;
  int _page = 0;
  bool _hasMore = true;

  // Regular fields for non-reactive state
  final Set<String> _selectedIds = {};
  Timer? _debounceTimer;
  final TextEditingController searchController = TextEditingController();

  // Getters
  List<Podcast> get subscriptions => _subscriptions;
  List<Episode> get recentEpisodes => _recentEpisodes;
  List<Map<String, dynamic>> get localAudioFiles => _localAudioFiles;
  List<YtDownload> get ytDownloads => _ytDownloads;
  List<DownloadedPodcast> get downloadedPodcasts => _downloadedPodcasts;
  bool get isLoading => _isLoading;
  LibraryTab get currentTab => _currentTab;
  bool get showSubscriptions => _currentTab == LibraryTab.subscriptions;
  bool get hasMore => _hasMore;
  Set<String> get selectedIds => _selectedIds;

  // Constructor
  MyLibraryViewModel() {
    loadYtDownloads();
    loadDownloadedPodcasts();
    loadLocalAudioFiles();
    loadInitialData();
    searchController.addListener(_onSearchChanged);
  }

  // Initialize method
  Future<void> loadInitialData() async {
    _isLoading = true;
    notifyListeners();

    // Load actual imported podcasts
    try {
      final ids = await LocalStorageService().getImportedPodcastIds();
      final reversedIds = ids.reversed.toList(); // Newest first

      final futures = reversedIds.map((id) async {
        try {
          final api_model.Podcast? apiPodcast = await ApiService()
              .getPodcastDetails(id);
          if (apiPodcast != null) {
            return Podcast(
              id: apiPodcast.id.toString(),
              title: apiPodcast.title,
              author: apiPodcast.author,
              imageUrl: apiPodcast.imageUrl,
              isNew: false,
            );
          }
        } catch (e) {
          debugPrint('Error loading podcast $id: $e');
        }
        return null;
      });

      final results = await Future.wait(futures);
      _subscriptions = results.whereType<Podcast>().toList();
    } catch (e) {
      debugPrint('Error loading subscriptions: $e');
      _subscriptions = [];
    }

    _recentEpisodes = await _loadRecentEpisodesFromProgress();

    _isLoading = false;
    notifyListeners();
  }

  Future<List<Episode>> _loadRecentEpisodesFromProgress() async {
    try {
      final checkpoints = await LocalStorageService().getPlaybackCheckpoints();
      final entries = checkpoints.entries.toList()
        ..sort((a, b) => b.value.savedAt.compareTo(a.value.savedAt));

      return entries.take(10).map((entry) {
        final checkpoint = entry.value;
        final remainingSeconds =
            (checkpoint.durationSeconds - checkpoint.positionSeconds).clamp(
              0,
              checkpoint.durationSeconds,
            );

        return Episode(
          id: entry.key,
          title: checkpoint.episodeTitle ?? 'Untitled Episode',
          podcastTitle: checkpoint.podcastName ?? 'Unknown Podcast',
          podcastAuthor: checkpoint.podcastName ?? 'Unknown Podcast',
          imageUrl: checkpoint.artworkUrl ?? '',
          duration: _formatDuration(remainingSeconds),
          fileSize: '',
          progress: checkpoint.progress,
          isCompleted: checkpoint.progress >= 0.95,
          publishedDate: checkpoint.savedAt,
        );
      }).toList();
    } catch (e) {
      debugPrint('Error loading progress checkpoints: $e');
      return [];
    }
  }

  String _formatDuration(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  // Toggle between Subscriptions and Downloads
  void toggleView(bool showSubs) {
    switchTab(showSubs ? LibraryTab.subscriptions : LibraryTab.downloads);
  }

  // Load local audio files
  Future<void> loadLocalAudioFiles() async {
    try {
      _localAudioFiles = await LocalStorageService().getLocalAudioImports();
      debugPrint(
        '📂 [Library] Loaded ${_localAudioFiles.length} local audio files',
      );
      notifyListeners();
    } catch (e) {
      debugPrint('❌ [Library] Error loading local audio: $e');
    }
  }

  // Switch between tabs
  void switchTab(LibraryTab tab) {
    if (_currentTab != tab) {
      _currentTab = tab;
      if (tab == LibraryTab.local) {
        loadLocalAudioFiles();
      } else if (tab == LibraryTab.downloads) {
        loadYtDownloads();
        loadDownloadedPodcasts();
      }
      notifyListeners();
    }
  }

  // Load YouTube downloads from Drift DB
  Future<void> loadYtDownloads() async {
    try {
      _ytDownloads = await AppDatabase.instance.getAllYtDownloads();
      debugPrint('📥 [Library] Loaded ${_ytDownloads.length} YT downloads');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ [Library] Error loading YT downloads: $e');
    }
  }

  // Load Podcast downloads from Drift DB
  Future<void> loadDownloadedPodcasts() async {
    try {
      _downloadedPodcasts = await AppDatabase.instance
          .getAllDownloadedPodcasts();
      debugPrint(
        '📥 [Library] Loaded ${_downloadedPodcasts.length} downloaded podcasts',
      );
      notifyListeners();
    } catch (e) {
      debugPrint('❌ [Library] Error loading downloaded podcasts: $e');
    }
  }

  // Delete a YouTube download
  Future<void> deleteYtDownloadItem(int id, String filePath) async {
    try {
      // Delete file
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
      // Delete DB record
      await AppDatabase.instance.deleteYtDownload(id);
      _ytDownloads.removeWhere((d) => d.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('❌ [Library] Error deleting YT download: $e');
    }
  }

  // Search functionality
  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _performSearch(searchController.text);
    });
  }

  void _performSearch(String query) {
    notifyListeners();
  }

  // Selection methods
  void toggleSelection(String id) {
    if (_selectedIds.contains(id)) {
      _selectedIds.remove(id);
    } else {
      _selectedIds.add(id);
    }
    notifyListeners();
  }

  void clearSelection() {
    _selectedIds.clear();
    notifyListeners();
  }

  // Episode progress update
  void updateEpisodeProgress(String episodeId, double progress) {
    final index = _recentEpisodes.indexWhere((ep) => ep.id == episodeId);
    if (index != -1) {
      _recentEpisodes[index].progress = progress;
      notifyListeners();
    }
  }

  // Load more for infinite scroll
  Future<void> loadMore() async {
    if (!_hasMore || _isLoading) return;

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    // Mock pagination
    _page++;
    if (_page >= 2) {
      _hasMore = false;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add new podcast (mock)
  void addNewPodcast() {
    notifyListeners();
  }

  // Mark as played/completed
  void markEpisodeAsCompleted(String episodeId) {
    final index = _recentEpisodes.indexWhere((ep) => ep.id == episodeId);
    if (index != -1) {
      _recentEpisodes[index].isCompleted = true;
      _recentEpisodes[index].progress = 1.0;
      notifyListeners();
    }
  }

  // See all recent episodes
  void seeAllRecent() {
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }
}
