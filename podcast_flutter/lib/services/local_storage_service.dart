import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalStorageService {
  final _storage = const FlutterSecureStorage();

  static const String _keyImportedPodcastIds = 'imported_podcast_ids';
  static const String _keyPlaybackCheckpoints = 'playback_checkpoints';
  static const String _keyOnboarded = 'onboarded';
  static const String _keyLocalAudioImports = 'local_audio_imports';

  static final LocalStorageService _instance = LocalStorageService._internal();
  factory LocalStorageService() => _instance;
  LocalStorageService._internal();

  Future<List<int>> getImportedPodcastIds() async {
    try {
      final idsString = await _storage.read(key: _keyImportedPodcastIds);
      if (idsString == null || idsString.isEmpty) {
        return [];
      }

      final decodedList = json.decode(idsString) as List<dynamic>;
      return decodedList.map((value) => value as int).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> addImportedPodcastId(int id) async {
    try {
      final currentIds = await getImportedPodcastIds();
      currentIds.remove(id);
      currentIds.add(id);
      await _storage.write(
        key: _keyImportedPodcastIds,
        value: json.encode(currentIds),
      );
    } catch (_) {}
  }

  Future<void> clearImportedPodcastIds() async {
    await _storage.delete(key: _keyImportedPodcastIds);
  }

  Future<bool> isOnboarded() async {
    try {
      final value = await _storage.read(key: _keyOnboarded);
      return value == 'true';
    } catch (_) {
      return false;
    }
  }

  Future<void> setOnboarded(bool value) async {
    await _storage.write(key: _keyOnboarded, value: value.toString());
  }

  Future<List<Map<String, dynamic>>> getLocalAudioImports() async {
    try {
      final dataString = await _storage.read(key: _keyLocalAudioImports);
      if (dataString == null || dataString.isEmpty) {
        return [];
      }

      final decodedList = json.decode(dataString) as List<dynamic>;
      return decodedList
          .map((entry) => Map<String, dynamic>.from(entry as Map))
          .toList();
    } catch (e) {
      debugPrint('[LocalStorage] Error reading local audio imports: $e');
      return [];
    }
  }

  Future<void> addLocalAudioImport(Map<String, dynamic> metadata) async {
    try {
      final currentImports = await getLocalAudioImports();
      metadata['id'] = -(DateTime.now().millisecondsSinceEpoch % 1000000000);
      currentImports.add(metadata);

      await _storage.write(
        key: _keyLocalAudioImports,
        value: json.encode(currentImports),
      );
    } catch (e) {
      debugPrint('[LocalStorage] Error saving local audio import: $e');
    }
  }

  Future<Map<String, PlaybackCheckpoint>> getPlaybackCheckpoints() async {
    try {
      final raw = await _storage.read(key: _keyPlaybackCheckpoints);
      if (raw == null || raw.isEmpty) {
        return {};
      }

      final decoded = Map<String, dynamic>.from(json.decode(raw) as Map);
      return decoded.map(
        (key, value) => MapEntry(
          key,
          PlaybackCheckpoint.fromJson(Map<String, dynamic>.from(value as Map)),
        ),
      );
    } catch (e) {
      debugPrint('[LocalStorage] Error reading playback checkpoints: $e');
      return {};
    }
  }

  Future<PlaybackCheckpoint?> getPlaybackCheckpoint(String key) async {
    final checkpoints = await getPlaybackCheckpoints();
    return checkpoints[key];
  }

  Future<void> savePlaybackCheckpoint(
    String key,
    PlaybackCheckpoint checkpoint,
  ) async {
    try {
      final checkpoints = await getPlaybackCheckpoints();
      checkpoints[key] = checkpoint;
      await _storage.write(
        key: _keyPlaybackCheckpoints,
        value: json.encode(
          checkpoints.map(
            (entryKey, value) => MapEntry(entryKey, value.toJson()),
          ),
        ),
      );
    } catch (e) {
      debugPrint('[LocalStorage] Error saving playback checkpoint: $e');
    }
  }

  Future<void> clearPlaybackCheckpoint(String key) async {
    try {
      final checkpoints = await getPlaybackCheckpoints();
      checkpoints.remove(key);
      await _storage.write(
        key: _keyPlaybackCheckpoints,
        value: json.encode(
          checkpoints.map(
            (entryKey, value) => MapEntry(entryKey, value.toJson()),
          ),
        ),
      );
    } catch (e) {
      debugPrint('[LocalStorage] Error clearing playback checkpoint: $e');
    }
  }

  static String buildRemotePlaybackKey(int episodeId) => 'episode:$episodeId';

  static String buildLocalPlaybackKey(String audioPath) => 'local:$audioPath';
}

class PlaybackCheckpoint {
  final int positionSeconds;
  final int durationSeconds;
  final DateTime savedAt;
  final String? episodeTitle;
  final String? podcastName;
  final String? artworkUrl;

  const PlaybackCheckpoint({
    required this.positionSeconds,
    required this.durationSeconds,
    required this.savedAt,
    this.episodeTitle,
    this.podcastName,
    this.artworkUrl,
  });

  double get progress {
    if (durationSeconds <= 0) {
      return 0;
    }
    return (positionSeconds / durationSeconds).clamp(0.0, 1.0);
  }

  Map<String, dynamic> toJson() {
    return {
      'positionSeconds': positionSeconds,
      'durationSeconds': durationSeconds,
      'savedAt': savedAt.toIso8601String(),
      'episodeTitle': episodeTitle,
      'podcastName': podcastName,
      'artworkUrl': artworkUrl,
    };
  }

  factory PlaybackCheckpoint.fromJson(Map<String, dynamic> json) {
    return PlaybackCheckpoint(
      positionSeconds: json['positionSeconds'] as int? ?? 0,
      durationSeconds: json['durationSeconds'] as int? ?? 0,
      savedAt:
          DateTime.tryParse(json['savedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      episodeTitle: json['episodeTitle']?.toString(),
      podcastName: json['podcastName']?.toString(),
      artworkUrl: json['artworkUrl']?.toString(),
    );
  }
}
