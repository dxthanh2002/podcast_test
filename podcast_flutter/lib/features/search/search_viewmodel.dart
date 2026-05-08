import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../models/podcast.dart';
import '../../services/api_service.dart';
import '../../services/local_storage_service.dart';
import 'modals/rss_modal.dart';
import 'modals/url_modal.dart';

class SearchViewModel extends ChangeNotifier {
  List<Discovery> _recentDiscoveries = [];
  List<Discovery> _searchResults = [];
  Set<int> _followingPodcastIds = {};
  String _searchQuery = '';
  bool _isLoading = false;

  final TextEditingController searchController = TextEditingController();
  final ApiService _apiService = ApiService();
  final LocalStorageService _localStorage = LocalStorageService();
  Timer? _debounceTimer;
  int _activeSearchRequestId = 0;

  List<Discovery> get recentDiscoveries => _recentDiscoveries;
  List<Discovery> get filteredDiscoveries =>
      _searchQuery.trim().isEmpty ? _recentDiscoveries : _searchResults;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  bool get hasActiveSearch => _searchQuery.trim().isNotEmpty;
  bool get needsLongerQuery =>
      _searchQuery.trim().isNotEmpty && _searchQuery.trim().length < 2;

  SearchViewModel() {
    searchController.addListener(_onSearchChanged);
  }

  Future<void> init() async {
    await _loadRecentDiscoveries();
  }

  Future<void> _loadRecentDiscoveries() async {
    _isLoading = true;
    notifyListeners();

    try {
      final ids = await _localStorage.getImportedPodcastIds();
      _followingPodcastIds = ids.toSet();

      final discoveries = <Discovery>[];
      for (final id in ids.reversed.take(12)) {
        final podcast = await _apiService.getPodcastDetails(id);
        if (podcast != null) {
          discoveries.add(Discovery.fromPodcast(podcast));
        }
      }
      _recentDiscoveries = discoveries;
    } catch (e) {
      debugPrint('Error loading recent discoveries: $e');
      _recentDiscoveries = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _onSearchChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 450), () {
      onSearchChanged(searchController.text);
    });
  }

  Future<void> onSearchChanged(String value) async {
    final trimmed = value.trim();
    _searchQuery = trimmed;

    if (trimmed.isEmpty) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    if (trimmed.length < 2) {
      _searchResults = [];
      notifyListeners();
      return;
    }

    _isLoading = true;
    notifyListeners();

    final requestId = ++_activeSearchRequestId;
    try {
      final podcasts = await _apiService.searchPodcasts(trimmed);
      if (requestId != _activeSearchRequestId || trimmed != _searchQuery) {
        return;
      }
      _searchResults = podcasts.map(Discovery.fromPodcast).toList();
    } catch (e) {
      debugPrint('Search error: $e');
      _searchResults = [];
    } finally {
      if (requestId != _activeSearchRequestId || trimmed != _searchQuery) {
        return;
      }
      _isLoading = false;
      notifyListeners();
    }
  }

  bool isFollowing(int podcastId) => _followingPodcastIds.contains(podcastId);

  void onShowPasteUrl(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return PasteUrlModal(
          onCheckLink: (url) {
            debugPrint('Checking: $url');
          },
          onAddToLibrary: (url) {
            debugPrint('Adding: $url');
            Navigator.pop(context);
          },
        );
      },
    );
  }

  void onShowImportRSS(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return ImportRSSModal(
          onSubscribe: (_) async {
            await _loadRecentDiscoveries();
          },
        );
      },
    );
  }

  void clearSearch() {
    searchController.clear();
    _searchQuery = '';
    _searchResults = [];
    notifyListeners();
  }

  Future<void> addDiscovery(int podcastId) async {
    if (isFollowing(podcastId)) {
      return;
    }

    await _localStorage.addImportedPodcastId(podcastId);
    _followingPodcastIds = {..._followingPodcastIds, podcastId};
    await _loadRecentDiscoveries();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  Future<void> importAudioFile(BuildContext context) async {
    var hasPermission = false;

    if (Platform.isAndroid) {
      if (await Permission.manageExternalStorage.request().isGranted) {
        hasPermission = true;
      } else if (await Permission.storage.request().isGranted) {
        hasPermission = true;
      }
    } else {
      hasPermission = await Permission.storage.request().isGranted;
    }

    if (!hasPermission) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Storage permission is required to save audio files'),
          ),
        );
      }
      return;
    }

    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result == null || result.files.single.path == null) {
      return;
    }

    final sourceFile = File(result.files.single.path!);
    final fileName = result.files.single.name;

    try {
      late Directory destinationDir;
      if (Platform.isAndroid) {
        destinationDir = Directory('/storage/emulated/0/Music/Podcast');
      } else {
        final appDocDir = await getApplicationDocumentsDirectory();
        destinationDir = Directory('${appDocDir.path}/Music/Podcast');
      }

      if (!await destinationDir.exists()) {
        await destinationDir.create(recursive: true);
      }

      final destinationPath = p.join(destinationDir.path, fileName);
      await sourceFile.copy(destinationPath);

      await _localStorage.addLocalAudioImport({
        'title': fileName,
        'author': 'Local Import',
        'imageUrl': '',
        'audioUrl': destinationPath,
        'dateAdded': DateTime.now().toIso8601String(),
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Audio imported successfully')),
        );
      }
    } catch (e) {
      debugPrint('Import error: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to import: $e')));
      }
    }
  }
}

class Discovery {
  final int podcastId;
  final String title;
  final String creator;
  final String thumbnailUrl;

  const Discovery({
    required this.podcastId,
    required this.title,
    required this.creator,
    required this.thumbnailUrl,
  });

  factory Discovery.fromPodcast(Podcast podcast) {
    return Discovery(
      podcastId: podcast.id,
      title: podcast.title,
      creator: podcast.author,
      thumbnailUrl: podcast.imageUrl,
    );
  }
}
