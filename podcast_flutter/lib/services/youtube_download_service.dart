import 'dart:io';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:drift/drift.dart';

import 'database/app_database.dart';

// ==================== VIDEO INFO MODEL ====================
class YtVideoInfo {
  final String videoId;
  final String title;
  final String author;
  final String thumbnailUrl;
  final String duration;

  const YtVideoInfo({
    required this.videoId,
    required this.title,
    required this.author,
    required this.thumbnailUrl,
    required this.duration,
  });
}

// ==================== YOUTUBE DOWNLOAD SERVICE ====================
class YoutubeDownloadService {
  static final YoutubeDownloadService _instance =
      YoutubeDownloadService._internal();
  factory YoutubeDownloadService() => _instance;
  YoutubeDownloadService._internal();

  // --- URL Validation ---
  static bool isValidYoutubeUrl(String url) {
    final patterns = [
      RegExp(
        r'^(https?://)?(www\.)?youtube\.com/watch\?v=[\w-]+',
        caseSensitive: false,
      ),
      RegExp(
        r'^(https?://)?(www\.)?youtu\.be/[\w-]+',
        caseSensitive: false,
      ),
      RegExp(
        r'^(https?://)?(www\.)?youtube\.com/shorts/[\w-]+',
        caseSensitive: false,
      ),
      RegExp(
        r'^(https?://)?m\.youtube\.com/watch\?v=[\w-]+',
        caseSensitive: false,
      ),
    ];
    return patterns.any((p) => p.hasMatch(url.trim()));
  }

  // --- Get Video Info ---
  Future<YtVideoInfo> getVideoInfo(String url) async {
    final yt = YoutubeExplode();
    try {
      final video = await yt.videos.get(url.trim());
      return YtVideoInfo(
        videoId: video.id.value,
        title: video.title,
        author: video.author,
        thumbnailUrl: video.thumbnails.highResUrl,
        duration: _formatDuration(video.duration),
      );
    } catch (e) {
      throw Exception('Cannot fetch video info: $e');
    } finally {
      yt.close();
    }
  }

  // --- Download Audio ---
  Future<YtDownload> downloadAudio(
    String url, {
    Function(double progress)? onProgress,
  }) async {
    final yt = YoutubeExplode();
    try {
      debugPrint('📥 [YtDownload] Starting download for: $url');

      final video = await yt.videos.get(url.trim());
      final videoId = video.id.value;
      debugPrint('📥 [YtDownload] Video: ${video.title}');

      // Check if already downloaded
      final existing = await AppDatabase.instance.getYtDownloadByVideoId(
        videoId,
      );
      if (existing != null) {
        if (File(existing.filePath).existsSync()) {
          debugPrint('📥 [YtDownload] Already downloaded');
          return existing;
        }
        await AppDatabase.instance.deleteYtDownload(existing.id);
      }

      // Get audio stream manifest using androidVr client (avoids ANDROID attestation block)
      debugPrint('📥 [YtDownload] Fetching stream manifest (androidVr)...');
      final manifest = await yt.videos.streamsClient.getManifest(
        videoId,
        ytClients: [YoutubeApiClient.androidVr],
      );

      // Filter out c=ANDROID streams (blocked by YouTube attestation)
      final allAudio = manifest.audioOnly.sortByBitrate();
      for (final s in allAudio) {
        final client = s.url.queryParameters['c'] ?? 'unknown';
        debugPrint(
          '📥 [YtDownload]   stream: c=$client, ${s.container.name}, '
          'bitrate: ${s.bitrate}, size: ${s.size.totalBytes} bytes, '
          'codec: ${s.audioCodec}',
        );
      }

      final audioStreams = allAudio
          .where((s) => s.url.queryParameters['c'] != 'ANDROID')
          .toList();
      if (audioStreams.isEmpty) {
        throw Exception('No playable audio streams available');
      }

      // Prefer mp4 (AAC → .m4a) at comparable quality, highest bitrate first
      final highestBitrate = audioStreams.first.bitrate.bitsPerSecond;
      final mp4Streams = audioStreams
          .where((s) => s.container == StreamContainer.mp4)
          .where((s) => s.bitrate.bitsPerSecond >= highestBitrate * 0.5)
          .toList();
      final streamInfo =
          mp4Streams.isNotEmpty ? mp4Streams.first : audioStreams.first;
      final totalBytes = streamInfo.size.totalBytes;
      debugPrint(
        '📥 [YtDownload] ✅ Selected: ${streamInfo.container.name}, '
        'bitrate: ${streamInfo.bitrate}, size: $totalBytes bytes',
      );

      // Create download directory
      final appDir = await getApplicationDocumentsDirectory();
      final downloadDir = Directory(p.join(appDir.path, 'yt_downloads'));
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      // Determine file path (.m4a for mp4 audio, otherwise use container name)
      final ext =
          streamInfo.container == StreamContainer.mp4 ? 'm4a' : streamInfo.container.name;
      final safeTitle = video.title
          .replaceAll(RegExp(r'[<>:"/\\|?*]'), '_')
          .substring(0, video.title.length.clamp(0, 80));
      final filePath = p.join(downloadDir.path, '$safeTitle.$ext');
      debugPrint('📥 [YtDownload] Saving to: $filePath');

      // Download using streamsClient with timeout
      debugPrint('📥 [YtDownload] Starting stream download (c=${streamInfo.url.queryParameters['c']})...');

      final file = File(filePath);
      final sink = file.openWrite();
      var receivedBytes = 0;

      final stream = yt.videos.streamsClient.get(streamInfo).timeout(
        const Duration(seconds: 30),
        onTimeout: (sink) {
          sink.addError(TimeoutException('No data received within 30 seconds'));
          sink.close();
        },
      );

      await for (final chunk in stream) {
        if (receivedBytes == 0) {
          debugPrint('📥 [YtDownload] First chunk: ${chunk.length} bytes');
        }
        sink.add(chunk);
        receivedBytes += chunk.length;

        final progress = totalBytes > 0
            ? (receivedBytes / totalBytes).clamp(0.0, 1.0)
            : (receivedBytes / (10 * 1024 * 1024)).clamp(0.0, 0.95);
        onProgress?.call(progress);
      }

      await sink.flush();
      await sink.close();
      debugPrint('📥 [YtDownload] Stream complete: $receivedBytes bytes');

      // Final 100% progress
      onProgress?.call(1.0);

      final fileSize = await file.length();
      debugPrint(
        '📥 [YtDownload] Download complete! '
        'Size: ${formatFileSize(fileSize)}',
      );

      if (fileSize == 0) {
        await file.delete();
        throw Exception('Download failed: file is empty (0 bytes)');
      }

      // Save to database
      await AppDatabase.instance.insertYtDownload(
        YtDownloadsCompanion.insert(
          videoId: videoId,
          title: video.title,
          author: video.author,
          thumbnailUrl: Value(video.thumbnails.highResUrl),
          filePath: filePath,
          downloadedAt: DateTime.now(),
          fileSize: Value(fileSize),
          duration: Value(_formatDuration(video.duration)),
        ),
      );

      // Return the inserted record
      final record = await AppDatabase.instance.getYtDownloadByVideoId(
        videoId,
      );
      if (record != null) return record;

      throw Exception('Failed to retrieve download record');
    } catch (e) {
      debugPrint('❌ [YtDownload] Error: $e');
      rethrow;
    } finally {
      yt.close();
    }
  }

  // --- Format Duration ---
  static String _formatDuration(Duration? duration) {
    if (duration == null) return '';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    }
    return '${minutes}m ${seconds}s';
  }

  // --- Format File Size ---
  static String formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
