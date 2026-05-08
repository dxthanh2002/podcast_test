import 'package:flutter/foundation.dart';
import '../models/episode.dart';

class QueueEpisode {
  final String id;
  final String title;
  final String podcastName;
  final String artworkUrl;
  final int durationSeconds;
  final String audioUrl;
  final int? podcastId;

  QueueEpisode({
    required this.id,
    required this.title,
    required this.podcastName,
    required this.artworkUrl,
    required this.durationSeconds,
    required this.audioUrl,
    this.podcastId,
  });

  factory QueueEpisode.fromEpisode(Episode episode) {
    return QueueEpisode(
      id: episode.id.toString(),
      title: episode.title,
      podcastName:
          episode.podcastTitle ?? episode.podcastAuthor ?? 'Unknown Podcast',
      artworkUrl: '',
      durationSeconds: episode.audioLengthSeconds ?? 0,
      audioUrl: episode.audioUrl,
      podcastId: episode.podcastId,
    );
  }
}

class QueueService extends ChangeNotifier {
  static final QueueService _instance = QueueService._();

  factory QueueService() => _instance;

  QueueService._();

  static QueueService get instance => _instance;

  final List<QueueEpisode> _queue = [];
  String? _currentPlayingId;

  List<QueueEpisode> get queue => List.unmodifiable(_queue);

  int get queueLength => _queue.length;

  bool get isEmpty => _queue.isEmpty;

  bool get isNotEmpty => _queue.isNotEmpty;

  String? get currentPlayingId => _currentPlayingId;

  void addToQueue(QueueEpisode episode) {
    _queue.add(episode);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index >= 0 && index < _queue.length) {
      final removedEpisode = _queue[index];
      _queue.removeAt(index);
      if (_currentPlayingId == removedEpisode.id) {
        _currentPlayingId = null;
      }
      notifyListeners();
    }
  }

  void reorder(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _queue.length) return;
    if (newIndex < 0 || newIndex > _queue.length) return;

    final episode = _queue.removeAt(oldIndex);
    final adjustedNewIndex = oldIndex < newIndex ? newIndex - 1 : newIndex;
    _queue.insert(adjustedNewIndex, episode);
    notifyListeners();
  }

  void clearQueue() {
    _queue.clear();
    _currentPlayingId = null;
    notifyListeners();
  }

  QueueEpisode? takeEpisodeById(String episodeId) {
    final index = _queue.indexWhere((episode) => episode.id == episodeId);
    if (index == -1) {
      return null;
    }

    final episode = _queue.removeAt(index);
    if (_currentPlayingId == episode.id) {
      _currentPlayingId = null;
    }
    notifyListeners();
    return episode;
  }

  QueueEpisode? playNext() {
    if (_queue.isEmpty) return null;
    final nextEpisode = _queue.removeAt(0);
    _currentPlayingId = null;
    notifyListeners();
    return nextEpisode;
  }

  void setCurrentPlaying(String? episodeId) {
    _currentPlayingId = episodeId;
    notifyListeners();
  }

  bool contains(String episodeId) {
    return _queue.any((episode) => episode.id == episodeId);
  }
}
