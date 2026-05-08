import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/podcast.dart';
import '../models/episode.dart';
import '../models/paged_response.dart';
import 'auth_service.dart';
import 'local_storage_service.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio dio;

  static String get baseUrl {
    // if (kIsWeb) {
    //   return 'http://localhost:3000/api';
    // }
    // // Use the PC's local IP address for physical Android devices
    // if (defaultTargetPlatform == TargetPlatform.android) {
    //   return 'http://192.168.0.33:3000/api';
    // }
    // iOS simulator or desktop
    return 'https://tipsily-euphemistical-sarah.ngrok-free.dev/api';
  }

  ApiService._internal() {
    dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    // Add Auth Interceptor
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add bearer token if available
          final token = await AuthService().getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) async {
          // If we get 401 or 403 Unauthorized/Forbidden, we try to re-authenticate silently
          if (e.response?.statusCode == 401 || e.response?.statusCode == 403) {
            final path = e.requestOptions.path;

            // Prevent infinite loop if /auth/login itself returns 401
            if (path != '/auth/login') {
              try {
                // Clear old token and fetch new one via anonymous login
                await AuthService().clearAuth();
                final success = await anonymousLogin();

                if (success) {
                  // Retry the failed request with new token
                  final newToken = await AuthService().getToken();
                  e.requestOptions.headers['Authorization'] =
                      'Bearer $newToken';

                  // Clone request body/params
                  final response = await dio.fetch(e.requestOptions);
                  return handler.resolve(response);
                }
              } catch (refreshErr) {
                // If refresh fails, proceed with original error
                return handler.next(e);
              }
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  /// Performs the anonymous login using the device ID and saves the token
  Future<bool> anonymousLogin() async {
    try {
      final authService = AuthService();
      final deviceId = await authService.getOrCreateDeviceId();

      // Creating a separate minimal Dio instance to prevent interceptor loops
      final loginDio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

      final response = await loginDio.post(
        '/auth/login',
        data: {'device_id': deviceId},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final token = response.data['token'];
        if (token != null) {
          await authService.saveToken(token);
          debugPrint('🎉 [API] Đăng nhập ẩn danh THÀNH CÔNG! Đã lưu Token.');
          return true;
        }
      }
      debugPrint(
        '❌ [API] Đăng nhập ẩn danh THẤT BẠI. Status: ${response.statusCode}',
      );
      return false;
    } catch (e) {
      debugPrint('❌ [API] Lỗi gọi API /auth/login: $e');
      return false;
    }
  }

  /// Adds a podcast via RSS feed URL
  Future<int?> addPodcast(String feedUrl) async {
    try {
      final response = await dio.post(
        '/podcasts/add',
        data: {'feedUrl': feedUrl},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        debugPrint('✅ [API] Podcast added successfully.');
        return response.data['id'] as int?;
      }
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        debugPrint('⚠️ [API] Podcast already exists. Returning existing ID.');
        return e.response?.data['id'] as int?;
      }
      debugPrint(
        '❌ [API] Error adding podcast: ${e.message} | Data: ${e.response?.data}',
      );
      return null;
    } catch (e) {
      debugPrint('❌ [API] Error adding podcast: $e');
      return null;
    }
  }

  /// Gets podcast details by ID
  Future<Podcast?> getPodcastDetails(int id) async {
    // Intercept local podcasts (IDs are negative)
    if (id < 0) {
      final localImports = await LocalStorageService().getLocalAudioImports();
      final match = localImports.firstWhere(
        (m) => m['id'] == id,
        orElse: () => {},
      );

      if (match.isNotEmpty) {
        return Podcast(
          id: id,
          title: match['title'] ?? 'Unknown',
          description: 'Imported local audio file',
          imageUrl: match['imageUrl'] ?? '',
          author: match['author'] ?? 'Local Import',
        );
      }
      return null;
    }

    try {
      final response = await dio.get('/podcasts/$id');
      if (response.statusCode == 200) {
        return Podcast.fromJson(Map<String, dynamic>.from(response.data));
      }
      return null;
    } catch (e) {
      debugPrint('❌ [API] Error fetching podcast details for id $id: $e');
      return null;
    }
  }

  /// Searches podcasts by query
  Future<List<Podcast>> searchPodcasts(String query) async {
    final trimmedQuery = query.trim();
    if (trimmedQuery.length < 2) {
      return [];
    }

    try {
      final response = await dio.get(
        '/podcasts/search',
        queryParameters: {'q': trimmedQuery},
      );

      if (response.statusCode == 200 && response.data is List) {
        return (response.data as List<dynamic>)
            .map(
              (item) =>
                  Podcast.fromJson(Map<String, dynamic>.from(item as Map)),
            )
            .toList();
      }
    } on DioException catch (e) {
      debugPrint(
        '[API] Error searching podcasts for "$trimmedQuery": ${e.message}',
      );
    } catch (e) {
      debugPrint('[API] Error searching podcasts for "$trimmedQuery": $e');
    }

    return [];
  }

  /// Gets paginated episodes for a podcast
  Future<PagedResponse<Episode>?> getPodcastEpisodes(
    int podcastId, {
    int page = 1,
    int limit = 20,
  }) async {
    // Intercept local podcasts (IDs are negative)
    if (podcastId < 0) {
      final localImports = await LocalStorageService().getLocalAudioImports();
      final match = localImports.firstWhere(
        (m) => m['id'] == podcastId,
        orElse: () => {},
      );

      if (match.isNotEmpty) {
        // Create a fake episode from the local import data
        final episode = Episode(
          id: podcastId,
          podcastId: podcastId,
          title: match['title'] ?? 'Unknown',
          description: 'Local audio file',
          audioUrl: match['audioUrl'] ?? '',
          duration: '0:00',
          publishDate: match['dateAdded'] != null
              ? DateTime.tryParse(match['dateAdded'])
              : DateTime.now(),
          audioLengthSeconds: 0,
        );

        return PagedResponse<Episode>(
          data: [episode],
          page: 1,
          limit: limit,
          total: 1,
          pages: 1,
        );
      }
      return null;
    }

    try {
      final response = await dio.get(
        '/podcasts/$podcastId/episodes',
        queryParameters: {'page': page, 'limit': limit},
      );

      if (response.statusCode == 200) {
        return PagedResponse<Episode>.fromJson(
          Map<String, dynamic>.from(response.data),
          Episode.fromJson,
        );
      }
      return null;
    } on DioException catch (e) {
      debugPrint(
        '❌ [API] Error fetching podcast episodes for podcastId $podcastId: ${e.message}',
      );
      return null;
    } catch (e) {
      debugPrint(
        '❌ [API] Error fetching podcast episodes for podcastId $podcastId: $e',
      );
      return null;
    }
  }

  /// Gets episode details by ID
  Future<Episode?> getEpisodeDetails(int episodeId) async {
    try {
      final response = await dio.get('/episodes/$episodeId');
      if (response.statusCode == 200) {
        return Episode.fromJson(Map<String, dynamic>.from(response.data));
      }
      return null;
    } on DioException catch (e) {
      debugPrint(
        '❌ [API] Error fetching episode details for id $episodeId: ${e.message}',
      );
      return null;
    } catch (e) {
      debugPrint(
        '❌ [API] Error fetching episode details for id $episodeId: $e',
      );
      return null;
    }
  }
}
