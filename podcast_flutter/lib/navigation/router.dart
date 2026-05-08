import 'package:flutter/material.dart';
import 'package:podcast_flutter/features/episode/episode_screen.dart';
import 'package:podcast_flutter/features/my_library/my_library_screen.dart';
import 'package:podcast_flutter/features/my_library/offline_episodes_screen.dart';
import 'package:podcast_flutter/features/onboard/login_screen.dart';
import 'package:podcast_flutter/features/podcast_player/player_screen.dart';
import 'package:podcast_flutter/features/queue/queue_screen.dart';
import 'package:podcast_flutter/features/search/search_screen.dart';
import 'package:podcast_flutter/navigation/routes.dart';
import 'package:podcast_flutter/services/database/app_database.dart';

import '../features/explore/explore_screen.dart';
import '../features/bottom_navigator.dart';
import '../features/setting/setting_screen.dart';

Route<dynamic> _fadePageRoute(Widget page, RouteSettings settings) {
  return PageRouteBuilder(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      return FadeTransition(
        opacity: animation,
        child: child,
      );
    },
  );
}

Route<dynamic> _slideUpPageRoute(Widget page, RouteSettings settings) {
  return PageRouteBuilder(
    settings: settings,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(0.0, 1.0);
      const end = Offset.zero;
      const curve = Curves.easeOutQuart;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));

      return SlideTransition(
        position: animation.drive(tween),
        child: child,
      );
    },
  );
}

Route<dynamic> appRouter(RouteSettings settings) {
  switch (settings.name) {
    case AppRoutes.explore:
      return _fadePageRoute(const ExploreScreen(), settings);

    case AppRoutes.search:
      return _fadePageRoute(const SearchScreen(), settings);

    case AppRoutes.myLibrary:
      return _fadePageRoute(const MyLibraryScreen(), settings);

    case AppRoutes.setting:
      return _fadePageRoute(const SettingScreen(), settings);

    case AppRoutes.login:
      return _fadePageRoute(const LogInScreen(), settings);

    case AppRoutes.episodes:
      final arg = settings.arguments;
      final podcastId = arg is int ? arg : int.tryParse(arg?.toString() ?? '');
      return _fadePageRoute(
        EpisodesScreen(podcastId: podcastId ?? 0),
        settings,
      );

    case AppRoutes.offlineEpisodes:
      final podcast = settings.arguments as DownloadedPodcast;
      return _fadePageRoute(
        OfflineEpisodesScreen(podcast: podcast),
        settings,
      );

    case AppRoutes.mediaPlayer:
      final arg = settings.arguments;
      if (arg is Map<String, dynamic>) {
        return _slideUpPageRoute(
          MediaPlayerScreen(localAudioData: arg),
          settings,
        );
      }
      final episodeId = arg is int ? arg.toString() : arg?.toString() ?? '0';
      return _slideUpPageRoute(
        MediaPlayerScreen(episodeId: episodeId),
        settings,
      );

    case AppRoutes.navigator:
      return _fadePageRoute(const BottomNavigator(), settings);

    case AppRoutes.queue:
      return _fadePageRoute(const QueueScreen(), settings);

    default:
      return _fadePageRoute(const BottomNavigator(), settings);
  }
}
