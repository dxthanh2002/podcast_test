import 'package:just_audio/just_audio.dart';

/// Singleton wrapper around [AudioPlayer] so the same playback session
/// persists across the full player screen and the mini-player bar.
class AudioPlayerService {
  AudioPlayerService._();
  static final AudioPlayerService instance = AudioPlayerService._();

  final AudioPlayer _player = AudioPlayer();

  // ── Expose the underlying player's streams ──

  Stream<Duration> get positionStream => _player.positionStream;
  Stream<Duration?> get durationStream => _player.durationStream;
  Stream<PlayerState> get playerStateStream => _player.playerStateStream;
  Stream<ProcessingState> get processingStateStream =>
      _player.processingStateStream;

  Duration get position => _player.position;
  Duration? get duration => _player.duration;
  bool get playing => _player.playing;

  // ── Controls ──

  /// Load a remote URL. Returns the total duration if available.
  Future<Duration?> setUrl(String url) async {
    return _player.setUrl(url);
  }

  /// Load a local file path.
  Future<Duration?> setFilePath(String path) async {
    return _player.setFilePath(path);
  }

  Future<void> play() => _player.play();
  Future<void> pause() => _player.pause();
  Future<void> stop() => _player.stop();
  Future<void> seek(Duration position) => _player.seek(position);
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  Future<void> dispose() => _player.dispose();
}
