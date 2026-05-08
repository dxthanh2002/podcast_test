import 'package:flutter/material.dart';

import 'audio_player_service.dart';

/// Singleton service that tracks the current playback state across the app.
/// Used by the mini-player bar to display info when the full player is minimized.
class PlayerStateService extends ChangeNotifier {
  PlayerStateService._();
  static final PlayerStateService instance = PlayerStateService._();

  String? _podcastId;
  String? _episodeId;
  String? _episodeTitle;
  String? _podcastName;
  String? _artworkUrl;
  String? _audioUrl;
  bool _isLocalSource = false;
  bool _isPlaying = false;
  double _progress = 0.0;
  bool _isActive = false;
  Color _ambientColor = const Color(0xFF1E3A5F);

  // Getters
  String? get podcastId => _podcastId;
  String? get episodeId => _episodeId;
  String? get episodeTitle => _episodeTitle;
  String? get podcastName => _podcastName;
  String? get artworkUrl => _artworkUrl;
  String? get audioUrl => _audioUrl;
  bool get isLocalSource => _isLocalSource;
  bool get isPlaying => _isPlaying;
  double get progress => _progress;
  bool get isActive => _isActive;
  Color get ambientColor => _ambientColor;

  /// Called by the full player ViewModel to sync state.
  void updateState({
    required String podcastId,
    required String episodeId,
    required String episodeTitle,
    required String podcastName,
    required String artworkUrl,
    required String audioUrl,
    required bool isLocalSource,
    required bool isPlaying,
    required double progress,
    required Color ambientColor,
  }) {
    _podcastId = podcastId;
    _episodeId = episodeId;
    _episodeTitle = episodeTitle;
    _podcastName = podcastName;
    _artworkUrl = artworkUrl;
    _audioUrl = audioUrl;
    _isLocalSource = isLocalSource;
    _isPlaying = isPlaying;
    _progress = progress;
    _ambientColor = ambientColor;
    _isActive = true;
    notifyListeners();
  }

  void togglePlayPause() {
    _isPlaying = !_isPlaying;
    // Delegate to real audio player
    if (_isPlaying) {
      AudioPlayerService.instance.play();
    } else {
      AudioPlayerService.instance.pause();
    }
    notifyListeners();
  }

  void clear() {
    _isActive = false;
    _episodeId = null;
    _isLocalSource = false;
    AudioPlayerService.instance.stop();
    notifyListeners();
  }
}
