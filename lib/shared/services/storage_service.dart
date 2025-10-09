import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:caracess/features/auth/data/models/user_model.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userKey = 'auth_user';
  static const String _fcmTokenKey = 'device_fcm_token';

  /// Save token (String)
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  /// Save FCM token for reuse during logout
  static Future<void> saveFcmToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_fcmTokenKey, token);
  }

  /// Get persisted FCM token
  static Future<String?> getFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_fcmTokenKey);
  }

  /// Remove cached FCM token
  static Future<void> removeFcmToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_fcmTokenKey);
  }

  /// Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    return token;
  }

  /// Save User - Enhanced with debugging
  static Future<void> saveUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final userJson = user.toJson();

      final jsonString = jsonEncode(userJson);

      await prefs.setString(_userKey, jsonString);

      // 🔍 VERIFY: Read back what was actually saved
      final savedJson = prefs.getString(_userKey);

      // 🔍 VERIFY: Parse it back to make sure it works
      if (savedJson != null) {}
    } catch (e) {
      rethrow;
    }
  }

  /// Get User - Enhanced with debugging
  static Future<UserModel?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userKey);

      if (userData != null) {
        final decodedData = jsonDecode(userData);

        final user = UserModel.fromJson(decodedData);

        return user;
      } else {
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  /// Get Raw User Data for debugging
  static Future<Map<String, dynamic>?> getRawUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);

      if (userJson != null) {
        final decoded = jsonDecode(userJson);
        return decoded;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Save refresh token
  static Future<void> saveRefreshToken(String refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_refreshTokenKey, refreshToken);
  }

  /// Get refresh token
  static Future<String?> getRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    final refreshToken = prefs.getString(_refreshTokenKey);
    return refreshToken;
  }

  /// Remove Token
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  /// Remove refresh token
  static Future<void> removeRefreshToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_refreshTokenKey);
  }

  /// Clear all auth data
  static Future<void> clearAllAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_fcmTokenKey);
  }

  /// Clear tokens only
  static Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
  }

  /// Clear user data only
  static Future<void> clearUserData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userKey);
  }
}
