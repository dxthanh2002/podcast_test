import 'package:flutter/material.dart';
import 'api_service.dart';
import 'auth_service.dart';
import 'local_storage_service.dart';

class AppService extends ChangeNotifier {
  bool _booted = false;
  bool _onboarded = false;
  bool _isDarkMode = false;

  bool get booted => _booted;
  bool get onboarded => _onboarded;
  bool get isDarkMode => false;

  AppService() {
    init();
  }

  Future<void> init() async {
    if (_booted) return;

    // Check onboarding status
    _onboarded = await LocalStorageService().isOnboarded();

    try {
      final authService = AuthService();
      final token = await authService.getToken();

      if (token == null) {
        debugPrint(
          '🔑 [Auth] Không tìm thấy Token. Bắt đầu đăng nhập ẩn danh...',
        );
        await ApiService().anonymousLogin();
      } else {
        debugPrint('✅ [Auth] Phát hiện Token có sẵn. Bỏ qua đăng nhập.');
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } catch (e) {
      debugPrint('Error during app boot: $e');
    }

    _booted = true;
    notifyListeners();
  }

  Future<void> completeOnboarding() async {
    _onboarded = true;
    await LocalStorageService().setOnboarded(true);
    notifyListeners();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}
