import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:palette_generator/palette_generator.dart';

import '../../models/podcast.dart' as p;
import '../../services/api_service.dart';
import '../../services/audio_player_service.dart';
import '../../services/local_storage_service.dart';
import '../../services/player_state_service.dart';
import '../../services/queue_service.dart';
import 'modals/options_modal.dart';
import 'modals/playspeed_modal.dart';
import 'modals/sleeptimer_modal.dart';
import 'modals/upnext_modal.dart';

class PodcastPlayerViewModel extends ChangeNotifier {
  final String? episodeId;
  final Map<String, dynamic>? localAudioData;

  Episode? _currentEpisode;
  bool _isPlaying = false;
  bool _isLoading = false;
  double _currentProgress = 0.0;
  int _currentSeconds = 0;
  int _totalSeconds = 0;
  double _playbackSpeed = 1.0;
  bool _sleepTimerActive = false;
  SleepTimerSettings _sleepTimerSettings = const SleepTimerSettings(
    mode: SleepTimerMode.off,
    minutes: 45,
  );
  DateTime? _sleepTimerExpiresAt;
  Color _ambientColor = const Color(0xFF1E3A5F);
  Timer? _sleepTimer;
  Timer? _sleepTimerTicker;
  bool _disposed = false;
  String? _playbackCheckpointKey;
  int _lastPersistedSeconds = 0;
  double _lastPersistedProgress = 0.0;
  bool _isPersistingCheckpoint = false;
  bool _hasQueuedCheckpointPersist = false;

  final AudioPlayerService _audioService = AudioPlayerService.instance;
  final LocalStorageService _localStorage = LocalStorageService();
  final List<StreamSubscription> _subscriptions = [];

  Episode? get currentEpisode => _currentEpisode;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  double get playbackSpeed => _playbackSpeed;
  bool get sleepTimerActive => _sleepTimerActive;
  Color get ambientColor => _ambientColor;
  int get upNextCount => QueueService.instance.queueLength;
  double get progress => _currentProgress;

  String get currentTime {
    final minutes = (_currentSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_currentSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get remainingTime {
    final remaining = _totalSeconds - _currentSeconds;
    if (remaining < 0) {
      return '00:00';
    }
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (remaining % 60).toString().padLeft(2, '0');
    return '-$minutes:$seconds';
  }

  String get sleepTimerLabel {
    if (!_sleepTimerActive) {
      return 'OFF';
    }
    if (_sleepTimerSettings.mode == SleepTimerMode.endOfEpisode) {
      return 'END';
    }
    final expiresAt = _sleepTimerExpiresAt;
    if (expiresAt == null) {
      return '${_sleepTimerSettings.minutes}m';
    }
    final remaining = expiresAt.difference(DateTime.now());
    if (remaining.inSeconds <= 0) {
      return '0m';
    }
    final minutes = remaining.inMinutes;
    final seconds = remaining.inSeconds % 60;
    if (minutes <= 0) {
      return '${seconds}s';
    }
    return '${minutes}m left';
  }

  PodcastPlayerViewModel({this.episodeId, this.localAudioData}) {
    QueueService.instance.addListener(_onQueueChanged);
  }

  Future<void> init() async {
    _listenToAudioStreams();
    if (localAudioData != null) {
      await _loadLocalAudio();
    } else if (episodeId != null) {
      await _loadEpisode(int.tryParse(episodeId!) ?? 0);
    }

    if (_currentEpisode != null) {
      _extractAmbientColor(_currentEpisode!.artworkUrl);
    }
  }

  void _onQueueChanged() {
    if (_disposed) {
      return;
    }
    notifyListeners();
  }

  void _listenToAudioStreams() {
    _subscriptions.add(
      _audioService.positionStream.listen((position) async {
        if (_disposed) {
          return;
        }

        _currentSeconds = position.inSeconds;
        if (_totalSeconds > 0) {
          _currentProgress = (_currentSeconds / _totalSeconds).clamp(0.0, 1.0);
        }

        await _persistPlaybackCheckpointIfNeeded();
        _syncToMiniPlayer();
        notifyListeners();
      }),
    );

    _subscriptions.add(
      _audioService.durationStream.listen((duration) {
        if (_disposed || duration == null) {
          return;
        }
        _totalSeconds = duration.inSeconds;
        notifyListeners();
      }),
    );

    _subscriptions.add(
      _audioService.playerStateStream.listen((state) async {
        if (_disposed) {
          return;
        }

        _isPlaying = state.playing;
        if (state.processingState == ProcessingState.completed) {
          _isPlaying = false;
          _currentProgress = 1.0;
          _currentSeconds = _totalSeconds;
          await _handleEpisodeCompletion();
        }

        _syncToMiniPlayer();
        notifyListeners();
      }),
    );
  }

  Future<void> _extractAmbientColor(String imageUrl) async {
    if (imageUrl.isEmpty) {
      return;
    }

    try {
      final generator = await PaletteGenerator.fromImageProvider(
        NetworkImage(imageUrl),
        size: const Size(100, 100),
      );
      if (_disposed) {
        return;
      }
      _ambientColor = generator.dominantColor?.color ?? const Color(0xFF1E3A5F);
    } catch (_) {
      if (_disposed) {
        return;
      }
      _ambientColor = const Color(0xFF1E3A5F);
    }
    notifyListeners();
  }

  Future<void> _loadEpisode(int id) async {
    _isLoading = true;
    notifyListeners();

    try {
      final episode = await ApiService().getEpisodeDetails(id);
      if (episode == null) {
        _currentEpisode = null;
        return;
      }

      p.Podcast? podcast;
      if (episode.podcastId != null) {
        podcast = await ApiService().getPodcastDetails(episode.podcastId!);
      }

      final durationSeconds =
          episode.audioLengthSeconds ?? _parseDurationSeconds(episode.duration);
      _totalSeconds = durationSeconds > 0 ? durationSeconds : 0;
      _currentSeconds = 0;
      _currentProgress = 0.0;
      _playbackCheckpointKey = LocalStorageService.buildRemotePlaybackKey(id);

      _currentEpisode = Episode(
        id: episode.id.toString(),
        podcastId: episode.podcastId?.toString() ?? '0',
        title: episode.title,
        podcastName:
            episode.podcastTitle ?? podcast?.title ?? 'Unknown Podcast',
        artworkUrl: podcast?.imageUrl ?? '',
        audioUrl: episode.audioUrl,
        durationSeconds: _totalSeconds,
      );

      if (episode.audioUrl.isNotEmpty) {
        final audioDuration = await _audioService.setUrl(episode.audioUrl);
        if (audioDuration != null && audioDuration.inSeconds > 0) {
          _totalSeconds = audioDuration.inSeconds;
          _currentEpisode = _currentEpisode!.copyWith(
            durationSeconds: _totalSeconds,
          );
        }
      }

      await _restorePlaybackCheckpoint();
      QueueService.instance.setCurrentPlaying(_currentEpisode?.id);
    } catch (e) {
      debugPrint('Error loading episode: $e');
    } finally {
      _isLoading = false;
      _syncToMiniPlayer();
      notifyListeners();
    }
  }

  Future<void> _loadLocalAudio() async {
    _isLoading = true;
    notifyListeners();

    try {
      final title = localAudioData!['title']?.toString() ?? 'Unknown';
      final author = localAudioData!['author']?.toString() ?? 'Local Import';
      final audioUrl = localAudioData!['audioUrl']?.toString() ?? '';
      final localEpisodeId = LocalStorageService.buildLocalPlaybackKey(
        audioUrl,
      );

      _currentEpisode = Episode(
        id: localEpisodeId,
        podcastId: '0',
        title: title,
        podcastName: author,
        artworkUrl: localAudioData!['imageUrl']?.toString() ?? '',
        audioUrl: audioUrl,
        durationSeconds: 0,
      );
      _playbackCheckpointKey = LocalStorageService.buildLocalPlaybackKey(
        audioUrl,
      );

      final duration = await _audioService.setFilePath(audioUrl);
      if (duration != null) {
        _totalSeconds = duration.inSeconds;
        _currentEpisode = _currentEpisode!.copyWith(
          durationSeconds: _totalSeconds,
        );
      }

      await _restorePlaybackCheckpoint();
      QueueService.instance.setCurrentPlaying(_currentEpisode?.id);
    } catch (e) {
      debugPrint('Error loading local audio: $e');
    } finally {
      _isLoading = false;
      _syncToMiniPlayer();
      notifyListeners();
    }
  }

  Future<void> _restorePlaybackCheckpoint() async {
    final checkpointKey = _playbackCheckpointKey;
    if (checkpointKey == null || _totalSeconds <= 0) {
      return;
    }

    final checkpoint = await _localStorage.getPlaybackCheckpoint(checkpointKey);
    if (checkpoint == null ||
        _shouldTreatAsCompleted(
          checkpoint.positionSeconds,
          checkpoint.durationSeconds,
        )) {
      await _localStorage.clearPlaybackCheckpoint(checkpointKey);
      return;
    }

    final restoreSeconds = checkpoint.positionSeconds.clamp(
      0,
      _totalSeconds - 1,
    );
    if (restoreSeconds <= 0) {
      return;
    }

    await _audioService.seek(Duration(seconds: restoreSeconds));
    _currentSeconds = restoreSeconds;
    _currentProgress = (restoreSeconds / _totalSeconds).clamp(0.0, 1.0);
    _lastPersistedSeconds = restoreSeconds;
    _lastPersistedProgress = _currentProgress;
  }

  int _parseDurationSeconds(String raw) {
    final value = raw.trim();
    if (value.isEmpty) {
      return 0;
    }

    final asInt = int.tryParse(value);
    if (asInt != null) {
      return asInt;
    }

    if (value.contains(':')) {
      final parts = value
          .split(':')
          .map((part) => int.tryParse(part) ?? 0)
          .toList();
      if (parts.length == 3) {
        return parts[0] * 3600 + parts[1] * 60 + parts[2];
      }
      if (parts.length == 2) {
        return parts[0] * 60 + parts[1];
      }
    }

    return 0;
  }

  void seekTo(double value) {
    final position = Duration(seconds: (value * _totalSeconds).round());
    _audioService.seek(position);
    _currentProgress = value.clamp(0.0, 1.0);
    _currentSeconds = position.inSeconds;
    _persistPlaybackCheckpoint(force: true);
    _syncToMiniPlayer();
    notifyListeners();
  }

  void togglePlayPause() {
    if (_isPlaying) {
      _audioService.pause();
    } else {
      _audioService.play();
    }
  }

  void replay10Seconds() {
    final newPos = Duration(
      seconds: (_currentSeconds - 10).clamp(0, _totalSeconds),
    );
    _audioService.seek(newPos);
  }

  void forward30Seconds() {
    final newPos = Duration(
      seconds: (_currentSeconds + 30).clamp(0, _totalSeconds),
    );
    _audioService.seek(newPos);
  }

  void playPrevious() {
    if (_currentSeconds > 5) {
      _audioService.seek(Duration.zero);
      return;
    }
    debugPrint('Loading previous episode');
  }

  void playNext() {
    final nextEpisode = QueueService.instance.playNext();
    if (nextEpisode == null) {
      _audioService.seek(Duration.zero);
      return;
    }
    _loadQueueEpisode(nextEpisode);
  }

  void showPlaybackSpeedModal(BuildContext context) async {
    double selectedSpeed = _playbackSpeed;

    final newSpeed = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return PlaybackSpeedModal(
              currentSpeed: selectedSpeed,
              onSpeedSelected: (speed) {
                setState(() {
                  selectedSpeed = speed;
                });
              },
              onDone: () {
                Navigator.pop(context, selectedSpeed);
              },
            );
          },
        );
      },
    );

    if (newSpeed != null && newSpeed != _playbackSpeed) {
      _playbackSpeed = newSpeed;
      _audioService.setSpeed(newSpeed);
      notifyListeners();
    }
  }

  void showSleepTimerModal(BuildContext context) async {
    final newSettings = await context.showSleepTimerModal(
      initialSettings: _sleepTimerSettings,
    );

    if (newSettings != null) {
      _applySleepTimerSettings(newSettings);
    }
  }

  void _applySleepTimerSettings(SleepTimerSettings settings) {
    _sleepTimer?.cancel();
    _sleepTimerTicker?.cancel();
    _sleepTimerSettings = settings;
    _sleepTimerActive = settings.isActive;
    _sleepTimerExpiresAt = null;

    if (!_sleepTimerActive) {
      notifyListeners();
      return;
    }

    if (settings.mode == SleepTimerMode.minutes) {
      _sleepTimerExpiresAt = DateTime.now().add(
        Duration(minutes: settings.minutes),
      );
      _sleepTimer = Timer(Duration(minutes: settings.minutes), () {
        _audioService.pause();
        _deactivateSleepTimer();
      });
      _sleepTimerTicker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (_disposed || !_sleepTimerActive) {
          return;
        }
        notifyListeners();
      });
    }

    notifyListeners();
  }

  void _deactivateSleepTimer() {
    _sleepTimer?.cancel();
    _sleepTimerTicker?.cancel();
    _sleepTimerActive = false;
    _sleepTimerExpiresAt = null;
    _sleepTimerSettings = const SleepTimerSettings(
      mode: SleepTimerMode.off,
      minutes: 45,
    );
    if (!_disposed) {
      notifyListeners();
    }
  }

  void showMoreOptions(BuildContext context) {
    if (_currentEpisode == null) {
      return;
    }
    context.showOptionsModal(episode: _currentEpisode!);
  }

  Future<void> showUpNextModal(BuildContext context) async {
    await context.showUpNextModal(
      currentEpisode: _currentEpisode,
      currentProgress: _currentProgress,
      queueEpisodes: QueueService.instance.queue,
      onEpisodeTap: jumpToQueuedEpisode,
      onClearQueue: QueueService.instance.clearQueue,
      onReorder: (oldIndex, newIndex) {
        QueueService.instance.reorder(oldIndex, newIndex);
      },
    );
  }

  Future<void> jumpToQueuedEpisode(String episodeId) async {
    final queuedEpisode = QueueService.instance.takeEpisodeById(episodeId);
    if (queuedEpisode == null) {
      return;
    }
    await _loadQueueEpisode(queuedEpisode);
  }

  void _syncToMiniPlayer() {
    if (_currentEpisode == null) {
      return;
    }
    PlayerStateService.instance.updateState(
      podcastId: _currentEpisode!.podcastId,
      episodeId: _currentEpisode!.id,
      episodeTitle: _currentEpisode!.title,
      podcastName: _currentEpisode!.podcastName,
      artworkUrl: _currentEpisode!.artworkUrl,
      audioUrl: _currentEpisode!.audioUrl,
      isLocalSource: _isLocalEpisode,
      isPlaying: _isPlaying,
      progress: _currentProgress,
      ambientColor: _ambientColor,
    );
  }

  Future<void> _handleEpisodeCompletion() async {
    final checkpointKey = _playbackCheckpointKey;
    if (checkpointKey != null) {
      await _localStorage.clearPlaybackCheckpoint(checkpointKey);
    }
    _lastPersistedSeconds = 0;
    _lastPersistedProgress = 0;

    if (_sleepTimerActive &&
        _sleepTimerSettings.mode == SleepTimerMode.endOfEpisode) {
      _deactivateSleepTimer();
      return;
    }

    if (QueueService.instance.isEmpty) {
      return;
    }

    final nextEpisode = QueueService.instance.playNext();
    if (nextEpisode != null) {
      await _loadQueueEpisode(nextEpisode);
    }
  }

  Future<void> _loadQueueEpisode(QueueEpisode episode) async {
    _isLoading = true;
    notifyListeners();

    try {
      _currentEpisode = Episode(
        id: episode.id,
        podcastId: episode.podcastId?.toString() ?? '0',
        title: episode.title,
        podcastName: episode.podcastName,
        artworkUrl: episode.artworkUrl,
        audioUrl: episode.audioUrl,
        durationSeconds: episode.durationSeconds,
      );

      _currentSeconds = 0;
      _currentProgress = 0.0;
      _totalSeconds = episode.durationSeconds;
      _playbackCheckpointKey = _buildPlaybackKeyForQueueEpisode(episode);

      final isRemote = _isRemoteUrl(episode.audioUrl);
      final duration = isRemote
          ? await _audioService.setUrl(episode.audioUrl)
          : await _audioService.setFilePath(episode.audioUrl);

      if (duration != null && duration.inSeconds > 0) {
        _totalSeconds = duration.inSeconds;
        _currentEpisode = _currentEpisode!.copyWith(
          durationSeconds: _totalSeconds,
        );
      }

      await _restorePlaybackCheckpoint();
      await _audioService.play();
      _extractAmbientColor(episode.artworkUrl);
      QueueService.instance.setCurrentPlaying(episode.id);
    } catch (e) {
      debugPrint('Error loading queue episode: $e');
    } finally {
      _isLoading = false;
      _syncToMiniPlayer();
      notifyListeners();
    }
  }

  String _buildPlaybackKeyForQueueEpisode(QueueEpisode episode) {
    if (_isRemoteUrl(episode.audioUrl)) {
      final remoteId = int.tryParse(episode.id);
      if (remoteId != null && remoteId > 0) {
        return LocalStorageService.buildRemotePlaybackKey(remoteId);
      }
    }
    return LocalStorageService.buildLocalPlaybackKey(episode.audioUrl);
  }

  bool get _isLocalEpisode => !_isRemoteUrl(_currentEpisode?.audioUrl ?? '');

  bool _isRemoteUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  bool _shouldTreatAsCompleted(int positionSeconds, int durationSeconds) {
    if (durationSeconds <= 0) {
      return false;
    }
    final progress = positionSeconds / durationSeconds;
    final remainingSeconds = durationSeconds - positionSeconds;
    return progress >= 0.95 || (durationSeconds > 60 && remainingSeconds <= 30);
  }

  Future<void> _persistPlaybackCheckpointIfNeeded() async {
    if (_currentEpisode == null ||
        _playbackCheckpointKey == null ||
        _totalSeconds <= 0) {
      return;
    }

    final secondsDelta = (_currentSeconds - _lastPersistedSeconds).abs();
    final progressDelta = (_currentProgress - _lastPersistedProgress).abs();
    if (secondsDelta < 15 && progressDelta < 0.03) {
      return;
    }

    await _persistPlaybackCheckpoint();
  }

  Future<void> _persistPlaybackCheckpoint({bool force = false}) async {
    final checkpointKey = _playbackCheckpointKey;
    if (checkpointKey == null || _totalSeconds <= 0) {
      return;
    }

    if (!force) {
      final secondsDelta = (_currentSeconds - _lastPersistedSeconds).abs();
      final progressDelta = (_currentProgress - _lastPersistedProgress).abs();
      if (secondsDelta < 15 && progressDelta < 0.03) {
        return;
      }
    }

    if (_isPersistingCheckpoint) {
      _hasQueuedCheckpointPersist = true;
      return;
    }

    _isPersistingCheckpoint = true;
    try {
      if (_shouldTreatAsCompleted(_currentSeconds, _totalSeconds)) {
        await _localStorage.clearPlaybackCheckpoint(checkpointKey);
        _lastPersistedSeconds = 0;
        _lastPersistedProgress = 0;
      } else {
        await _localStorage.savePlaybackCheckpoint(
          checkpointKey,
          PlaybackCheckpoint(
            positionSeconds: _currentSeconds,
            durationSeconds: _totalSeconds,
            savedAt: DateTime.now(),
            episodeTitle: _currentEpisode?.title,
            podcastName: _currentEpisode?.podcastName,
            artworkUrl: _currentEpisode?.artworkUrl,
          ),
        );
        _lastPersistedSeconds = _currentSeconds;
        _lastPersistedProgress = _currentProgress;
      }
    } finally {
      _isPersistingCheckpoint = false;
    }

    if (_hasQueuedCheckpointPersist) {
      _hasQueuedCheckpointPersist = false;
      await _persistPlaybackCheckpoint(force: true);
    }
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    QueueService.instance.removeListener(_onQueueChanged);
    _sleepTimer?.cancel();
    _sleepTimerTicker?.cancel();
    unawaited(_persistPlaybackCheckpoint(force: true));
    Future.microtask(_syncToMiniPlayer);
    super.dispose();
  }
}

class Episode {
  final String id;
  final String podcastId;
  final String title;
  final String podcastName;
  final String artworkUrl;
  final String audioUrl;
  final int durationSeconds;

  const Episode({
    required this.id,
    required this.podcastId,
    required this.title,
    required this.podcastName,
    required this.artworkUrl,
    required this.audioUrl,
    required this.durationSeconds,
  });

  Episode copyWith({
    String? id,
    String? podcastId,
    String? title,
    String? podcastName,
    String? artworkUrl,
    String? audioUrl,
    int? durationSeconds,
  }) {
    return Episode(
      id: id ?? this.id,
      podcastId: podcastId ?? this.podcastId,
      title: title ?? this.title,
      podcastName: podcastName ?? this.podcastName,
      artworkUrl: artworkUrl ?? this.artworkUrl,
      audioUrl: audioUrl ?? this.audioUrl,
      durationSeconds: durationSeconds ?? this.durationSeconds,
    );
  }
}
