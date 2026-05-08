import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

class AuthService {
  final _storage = const FlutterSecureStorage();

  static const String keyDeviceId = 'device_id';
  static const String keyAccessToken = 'access_token';

  // Singleton pattern is common for auth services, or it can be provided
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  /// Retrieves existing device_id or creates one if it doesn't exist
  Future<String> getOrCreateDeviceId() async {
    String? deviceId = await _storage.read(key: keyDeviceId);

    if (deviceId == null) {
      deviceId = const Uuid().v4();
      await _storage.write(key: keyDeviceId, value: deviceId);
    }

    return deviceId;
  }

  /// Saves the access token to secure storage
  Future<void> saveToken(String token) async {
    await _storage.write(key: keyAccessToken, value: token);
  }

  /// Retrieves the saved access token
  Future<String?> getToken() async {
    return await _storage.read(key: keyAccessToken);
  }

  /// Clears auth data (useful for testing or full reset)
  Future<void> clearAuth() async {
    await _storage.delete(key: keyAccessToken);
    // Optionally delete deviceId if we really want a fresh start
    // await _storage.delete(key: keyDeviceId);
  }
}
