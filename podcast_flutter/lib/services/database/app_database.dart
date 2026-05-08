import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

part 'app_database.g.dart';

// ==================== YT DOWNLOADS TABLE ====================
class YtDownloads extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get videoId => text().withLength(min: 1, max: 32)();
  TextColumn get title => text()();
  TextColumn get author => text()();
  TextColumn get thumbnailUrl => text().withDefault(const Constant(''))();
  TextColumn get filePath => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  TextColumn get duration => text().withDefault(const Constant(''))();
  DateTimeColumn get downloadedAt => dateTime()();
}

// ==================== DOWNLOADED PODCASTS TABLE ====================
class DownloadedPodcasts extends Table {
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get author => text()();
  TextColumn get imageUrl => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== DOWNLOADED EPISODES TABLE ====================
class DownloadedEpisodes extends Table {
  IntColumn get id => integer()();
  IntColumn get podcastId => integer()();
  TextColumn get title => text()();
  TextColumn get description => text()();
  TextColumn get duration => text()();
  TextColumn get filePath => text()();
  IntColumn get fileSize => integer().withDefault(const Constant(0))();
  DateTimeColumn get downloadedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

// ==================== DATABASE ====================
@DriftDatabase(tables: [YtDownloads, DownloadedPodcasts, DownloadedEpisodes])
class AppDatabase extends _$AppDatabase {
  AppDatabase._internal() : super(_openConnection());

  static AppDatabase? _instance;
  static AppDatabase get instance => _instance ??= AppDatabase._internal();

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.createTable(downloadedPodcasts);
          await m.createTable(downloadedEpisodes);
        }
      },
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(name: 'podcast_app_db');
  }

  // --- Debug: print DB file path ---
  static Future<void> printDbPath() async {
    try {
      // drift_flutter uses getApplicationDocumentsDirectory on mobile
      final docDir = await getApplicationDocumentsDirectory();
      final dbPath = p.join(docDir.path, 'podcast_app_db.sqlite');
      final file = File(dbPath);
      final exists = await file.exists();
      debugPrint('🗄️ [DB] Path: $dbPath');
      debugPrint('🗄️ [DB] Exists: $exists');
      if (exists) {
        final size = await file.length();
        debugPrint('🗄️ [DB] Size: ${(size / 1024).toStringAsFixed(1)} KB');
      }

      // Also check applicationSupport (drift_flutter may use this on some platforms)
      try {
        final supportDir = await getApplicationSupportDirectory();
        final altPath = p.join(supportDir.path, 'podcast_app_db.sqlite');
        final altFile = File(altPath);
        if (await altFile.exists()) {
          debugPrint('🗄️ [DB] Also found at support dir: $altPath');
          debugPrint('🗄️ [DB] Support size: ${(await altFile.length() / 1024).toStringAsFixed(1)} KB');
        }
      } catch (_) {}
    } catch (e) {
      debugPrint('🗄️ [DB] Error resolving path: $e');
    }
  }

  // --- YtDownloads CRUD ---

  Future<List<YtDownload>> getAllYtDownloads() async {
    final results = await (select(ytDownloads)
          ..orderBy([
            (t) => OrderingTerm(
                  expression: t.downloadedAt,
                  mode: OrderingMode.desc,
                ),
          ]))
        .get();
    debugPrint('🗄️ [DB] getAllYtDownloads → ${results.length} records');
    for (final r in results) {
      debugPrint('🗄️ [DB]   #${r.id} "${r.title}" | file: ${r.filePath} | size: ${r.fileSize}');
    }
    return results;
  }

  Future<int> insertYtDownload(YtDownloadsCompanion entry) async {
    final id = await into(ytDownloads).insert(entry);
    debugPrint('🗄️ [DB] insertYtDownload → id=$id, title=${entry.title.value}');
    return id;
  }

  Future<int> deleteYtDownload(int id) async {
    final count = await (delete(ytDownloads)..where((t) => t.id.equals(id))).go();
    debugPrint('🗄️ [DB] deleteYtDownload id=$id → deleted $count rows');
    return count;
  }

  Future<YtDownload?> getYtDownloadByVideoId(String videoId) async {
    final result = await (select(ytDownloads)..where((t) => t.videoId.equals(videoId)))
        .getSingleOrNull();
    debugPrint('🗄️ [DB] getByVideoId "$videoId" → ${result != null ? "found #${result.id}" : "not found"}');
    return result;
  }

  // --- DownloadedPodcasts CRUD ---

  Future<List<DownloadedPodcast>> getAllDownloadedPodcasts() async {
    return await select(downloadedPodcasts).get();
  }

  Future<void> insertDownloadedPodcast(DownloadedPodcastsCompanion entry) async {
    await into(downloadedPodcasts).insertOnConflictUpdate(entry);
  }

  Future<int> deleteDownloadedPodcast(int id) async {
    return await (delete(downloadedPodcasts)..where((t) => t.id.equals(id))).go();
  }

  // --- DownloadedEpisodes CRUD ---

  Future<List<DownloadedEpisode>> getDownloadedEpisodesByPodcastId(int podcastId) async {
    return await (select(downloadedEpisodes)..where((t) => t.podcastId.equals(podcastId))).get();
  }

  Future<void> insertDownloadedEpisode(DownloadedEpisodesCompanion entry) async {
    await into(downloadedEpisodes).insertOnConflictUpdate(entry);
  }

  Future<DownloadedEpisode?> getDownloadedEpisodeById(int id) async {
    return await (select(downloadedEpisodes)..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<int> deleteDownloadedEpisode(int id) async {
    return await (delete(downloadedEpisodes)..where((t) => t.id.equals(id))).go();
  }

  Future<List<DownloadedEpisode>> getAllDownloadedEpisodes() async {
    return await select(downloadedEpisodes).get();
  }
}
