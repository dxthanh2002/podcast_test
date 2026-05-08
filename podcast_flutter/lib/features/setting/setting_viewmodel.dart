import 'package:flutter/material.dart';
import 'dart:async';

// ================ MOCK DATA MODEL ================
class SettingOption {
  final String id;
  final String title;
  final String? subtitle;
  String? value;
  final IconData icon;
  final SettingType type;
  final List<String>? availableValues;
  bool isEnabled;
  String? selectedValue;

  SettingOption({
    required this.id,
    required this.title,
    this.subtitle,
    this.value,
    required this.icon,
    required this.type,
    this.availableValues,
    this.isEnabled = false,
    this.selectedValue,
  });
}

enum SettingType { navigation, toggle, info, external, button }

class UserProfile {
  final String name;
  final String email;
  final String imageUrl;
  final String subscriptionType;

  UserProfile({
    required this.name,
    required this.email,
    required this.imageUrl,
    required this.subscriptionType,
  });
}

// Mock data service
class MockSettingsDataService {
  static UserProfile getUserProfile() {
    return UserProfile(
      name: 'Alex Morgan',
      email: 'alex.morgan@example.com',
      imageUrl:
          'https://lh3.googleusercontent.com/aida-public/AB6AXuAt-LOmkiOC7PKTZni2aUbhH7TrgurqTqLZxSaPn9nRkXsbO26Zmd0w31Lf8z6v7DJjn6coFcHf-ZKNNRiWL0vNm8B1_DP3lsxOICjQT4yQMeelp9QJQVXv92sqmRLGgjZaLlhbZLdWfGRzen-Y-2ADd5vr4PLhypEuBO7lHHyjtBXd1BUCwU-2Rq8Ohv3aW7kuM-2cVpY7APMStuA-dY5gV4OlUqL4gDtePszEKLj0qwErRK_9BGsYWhuVZ26U5e86C_nEVY1yImo',
      subscriptionType: 'Premium Active',
    );
  }

  static List<SettingOption> getAccountSettings() {
    return [
      SettingOption(
        id: 'profile',
        title: 'Profile Information',
        icon: Icons.person,
        type: SettingType.navigation,
      ),
      SettingOption(
        id: 'subscription',
        title: 'Subscription',
        subtitle: 'Premium Active',
        icon: Icons.workspace_premium,
        type: SettingType.navigation,
      ),
    ];
  }

  static List<SettingOption> getDownloadSettings() {
    return [
      SettingOption(
        id: 'wifi_only',
        title: 'Download over Wi-Fi only',
        icon: Icons.wifi,
        type: SettingType.toggle,
        isEnabled: true,
      ),
      SettingOption(
        id: 'auto_delete',
        title: 'Auto-delete played',
        icon: Icons.auto_delete,
        type: SettingType.toggle,
        isEnabled: false,
      ),
    ];
  }

  static List<SettingOption> getSupportSettings() {
    return [
      SettingOption(
        id: 'about',
        title: 'About Version',
        icon: Icons.info,
        type: SettingType.info,
        value: 'v2.4.1',
      ),
      SettingOption(
        id: 'help',
        title: 'Help Center',
        icon: Icons.help,
        type: SettingType.external,
      ),
    ];
  }
}

// ================ VIEWMODEL ================
class SettingsViewModel extends ChangeNotifier {
  // State fields
  UserProfile? _userProfile;
  List<SettingOption> _accountSettings = [];
  List<SettingOption> _downloadSettings = [];
  List<SettingOption> _supportSettings = [];
  bool _isLoading = false;
  bool _isLoggingOut = false;

  // Getters
  UserProfile? get userProfile => _userProfile;
  List<SettingOption> get accountSettings => _accountSettings;
  List<SettingOption> get downloadSettings => _downloadSettings;
  List<SettingOption> get supportSettings => _supportSettings;
  bool get isLoading => _isLoading;
  bool get isLoggingOut => _isLoggingOut;

  // Constructor
  SettingsViewModel() {
    loadSettings();
  }

  // Initialize method
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Load mock data
    _userProfile = MockSettingsDataService.getUserProfile();
    _accountSettings = MockSettingsDataService.getAccountSettings();
    _downloadSettings = MockSettingsDataService.getDownloadSettings();
    _supportSettings = MockSettingsDataService.getSupportSettings();

    _isLoading = false;
    notifyListeners();
  }

  // Toggle method for switch settings
  void toggleSetting(String id, bool value) {
    // Find and update the setting in appropriate list
    _updateSettingInList(_downloadSettings, id, value);

    // Notify listeners
    notifyListeners();
  }

  void _updateSettingInList(
    List<SettingOption> settings,
    String id,
    bool value,
  ) {
    try {
      final index = settings.indexWhere((setting) => setting.id == id);
      if (index != -1) {
        settings[index].isEnabled = value;
      }
    } catch (e) {
      // Handle error silently
    }
  }

  // Navigation method
  void navigateToSetting(BuildContext context, SettingOption setting) {
    switch (setting.id) {
      case 'profile':
        _showComingSoon(context, 'Profile Information');
        break;
      case 'subscription':
        _showComingSoon(context, 'Subscription');
        break;
      case 'about':
        _showComingSoon(context, 'About');
        break;
      case 'help':
        _launchHelpCenter(context);
        break;
      default:
        _showComingSoon(context, setting.title);
        break;
    }
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature coming soon!'),
        backgroundColor: const Color(0xFF3c83f6),
      ),
    );
  }

  void _launchHelpCenter(BuildContext context) {
    _showComingSoon(context, 'Help Center');
  }

  // Logout method
  Future<void> logout(BuildContext context) async {
    _isLoggingOut = true;
    notifyListeners();

    final messenger = ScaffoldMessenger.of(context);

    // Simulate logout process
    await Future.delayed(const Duration(milliseconds: 800));

    _isLoggingOut = false;
    notifyListeners();

    // Show logout message
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Logged out successfully'),
        backgroundColor: Color(0xFF3c83f6),
      ),
    );
  }
}
