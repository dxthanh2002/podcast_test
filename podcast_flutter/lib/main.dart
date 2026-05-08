import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:podcast_flutter/features/onboard/onboard_screen.dart';
import 'package:provider/provider.dart';

import 'features/bottom_navigator.dart';
import 'services/app.dart';
import 'theme/colors.dart';
import 'theme/theme_data.dart';
import 'navigation/router.dart';

import 'package:flutter/services.dart';
import 'services/database/app_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  debugPaintSizeEnabled = false; // 👈 bật để debug layout

  // Debug: print DB path on startup
  AppDatabase.printDbPath();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AppService())],
      child: Consumer<AppService>(
        builder: (context, appService, child) {
          return MaterialApp(
            title: 'Podcast',
            // Always use dark theme until light theme is developed
            theme: appService.isDarkMode
                ? AppTheme.darkTheme
                : AppTheme.darkTheme,
            onGenerateRoute: appRouter,
            home: const AppRoot(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class AppRoot extends StatelessWidget {
  const AppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppService>(
      builder: (context, appService, _) {
        if (!appService.booted) {
          // loading
          return Scaffold(
            backgroundColor: AppColors.background,
            body: const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.primaryBlue,
                ),
              ),
            ),
          );
        }

        // Show onboarding for first time users, otherwise go to main
        if (!appService.onboarded) {
          return const OnboardingScreen();
        }

        return BottomNavigator();
      },
    );
  }
}
