import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:drift/drift.dart';

import '../models/episode.dart';
import '../models/podcast.dart';
import 'database/app_database.dart';

class PodcastDownloadService extends ChangeNotifier {
  static final PodcastDownloadService _instance = PodcastDownloadService._internal();
  factory PodcastDownloadService() => _instance;
  PodcastDownloadService._internal();

  final Dio _dio = Dio();
  final Map<int, double> _downloadProgress = {};

  double? getProgress(int episodeId) => _downloadProgress[episodeId];
  bool isDownloading(int episodeId) => _downloadProgress.containsKey(episodeId);

  Future<void> downloadEpisode(Episode episode, Podcast podcast) async {
    if (isDownloading(episode.id)) return;

    // Check if already downloaded
    final existing = await AppDatabase.instance.getDownloadedEpisodeById(episode.id);
    if (existing != null) {
      if (await File(existing.filePath).exists()) {
        debugPrint('📥 [Download] Episode ${episode.id} already downloaded at ${existing.filePath}');
        return;
      } else {
        // Record exists but file is missing, delete record and re-download
        await AppDatabase.instance.deleteDownloadedEpisode(episode.id);
      }
    }

    try {
      _downloadProgress[episode.id] = 0.0;
      notifyListeners();

      final appDir = await getApplicationDocumentsDirectory();
      final downloadDir = Directory(p.join(appDir.path, 'podcasts', podcast.id.toString()));
      if (!await downloadDir.exists()) {
        await downloadDir.create(recursive: true);
      }

      final fileName = '${episode.id}.mp3';
      final filePath = p.join(downloadDir.path, fileName);

      debugPrint('📥 [Download] Starting download: ${episode.title}');
      debugPrint('📥 [Download] From: ${episode.audioUrl}');
      debugPrint('📥 [Download] To: $filePath');

      await _dio.download(
        episode.audioUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            _downloadProgress[episode.id] = received / total;
            notifyListeners();
          }
        },
      );

      // Save to database
      await AppDatabase.instance.insertDownloadedPodcast(
        DownloadedPodcastsCompanion.insert(
          id: Value(podcast.id),
          title: podcast.title,
          author: podcast.author,
          imageUrl: podcast.imageUrl,
        ),
      );

      final file = File(filePath);
      final fileSize = await file.length();

      await AppDatabase.instance.insertDownloadedEpisode(
        DownloadedEpisodesCompanion.insert(
          id: Value(episode.id),
          podcastId: podcast.id,
          title: episode.title,
          description: episode.description,
          duration: episode.duration,
          filePath: filePath,
          fileSize: Value(fileSize),
          downloadedAt: DateTime.now(),
        ),
      );

      debugPrint('📥 [Download] Download complete for: ${episode.title}');
    } catch (e) {
      debugPrint('❌ [Download] Error downloading episode: $e');
      // Cleanup file if failed
      try {
        final appDir = await getApplicationDocumentsDirectory();
        final filePath = p.join(appDir.path, 'podcasts', podcast.id.toString(), '${episode.id}.mp3');
        final file = File(filePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    } finally {
      _downloadProgress.remove(episode.id);
      notifyListeners();
    }
  }

  Future<void> downloadAllEpisodes(List<Episode> episodes, Podcast podcast) async {
    for (final episode in episodes) {
      // Small delay between downloads to avoid flooding
      await Future.delayed(const Duration(milliseconds: 200));
      await downloadEpisode(episode, podcast);
    }
  }

  Future<bool> isEpisodeDownloaded(int episodeId) async {
    final episode = await AppDatabase.instance.getDownloadedEpisodeById(episodeId);
    if (episode == null) return false;
    return File(episode.filePath).existsSync();
  }

  Future<void> deleteDownloadedEpisode(int episodeId) async {
    final episode = await AppDatabase.instance.getDownloadedEpisodeById(episodeId);
    if (episode != null) {
      final file = File(episode.filePath);
      if (await file.exists()) {
        await file.delete();
      }
      await AppDatabase.instance.deleteDownloadedEpisode(episodeId);
      
      final remaining = await AppDatabase.instance.getDownloadedEpisodesByPodcastId(episode.podcastId);
      if (remaining.isEmpty) {
        await AppDatabase.instance.deleteDownloadedPodcast(episode.podcastId);
      }
      notifyListeners();
    }
  }
}
