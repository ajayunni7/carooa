import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:caracess/features/auth/data/models/user_model.dart';

class StorageService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'auth_user';

  /// Save token (String)
  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    debugPrint('💾 SAVING TOKEN: $token');
    await prefs.setString(_tokenKey, token);

    // Verify token was saved
    final savedToken = prefs.getString(_tokenKey);
    debugPrint('✅ TOKEN VERIFIED SAVED: $savedToken');
  }

  /// Get token
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    debugPrint('📖 READING TOKEN: $token');
    return token;
  }

  /// Save User - Enhanced with debugging
  static Future<void> saveUser(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      debugPrint('💾 SAVING USER TO STORAGE:');
      debugPrint('  - User ID: ${user.id}');
      debugPrint('  - Username: "${user.username}"');
      debugPrint('  - Email: "${user.email}"');
      debugPrint('  - Phone: "${user.phone}"');
      debugPrint('  - Phone length: ${user.phone.length}');
      debugPrint('  - Phone isEmpty: ${user.phone.isEmpty}');

      final userJson = user.toJson();
      debugPrint('  - UserModel.toJson(): $userJson');

      final jsonString = jsonEncode(userJson);
      debugPrint('  - JSON String: $jsonString');

      await prefs.setString(_userKey, jsonString);

      // 🔍 VERIFY: Read back what was actually saved
      final savedJson = prefs.getString(_userKey);
      debugPrint('✅ VERIFIED SAVED DATA: $savedJson');

      // 🔍 VERIFY: Parse it back to make sure it works
      if (savedJson != null) {
        final parsedData = jsonDecode(savedJson);
        debugPrint('✅ VERIFIED PARSED DATA: $parsedData');
        debugPrint('✅ VERIFIED PARSED PHONE: "${parsedData['phone']}"');
      }
    } catch (e) {
      debugPrint('❌ ERROR SAVING USER: $e');
      rethrow;
    }
  }

  /// Get User - Enhanced with debugging
  static Future<UserModel?> getUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userData = prefs.getString(_userKey);

      debugPrint('📖 READING USER FROM STORAGE:');
      debugPrint('  - Raw JSON string: $userData');

      if (userData != null) {
        final decodedData = jsonDecode(userData);
        debugPrint('  - Decoded JSON: $decodedData');
        debugPrint('  - JSON keys: ${decodedData.keys.toList()}');
        debugPrint('  - Raw phone from JSON: "${decodedData['phone']}"');

        final user = UserModel.fromJson(decodedData);
        debugPrint('  - Parsed UserModel:');
        debugPrint('    - ID: ${user.id}');
        debugPrint('    - Username: "${user.username}"');
        debugPrint('    - Email: "${user.email}"');
        debugPrint('    - Phone: "${user.phone}"');
        debugPrint('    - Phone length: ${user.phone.length}');
        debugPrint('    - Phone isEmpty: ${user.phone.isEmpty}');

        return user;
      } else {
        debugPrint('  - No user data found in storage');
        return null;
      }
    } catch (e) {
      debugPrint('❌ ERROR READING USER: $e');
      return null;
    }
  }

  /// Get Raw User Data for debugging
  static Future<Map<String, dynamic>?> getRawUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userJson = prefs.getString(_userKey);
      debugPrint('🔍 RAW USER DATA: $userJson');

      if (userJson != null) {
        final decoded = jsonDecode(userJson);
        debugPrint('🔍 RAW DECODED DATA: $decoded');
        return decoded;
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error getting raw user data: $e');
      return null;
    }
  }

  /// Remove Token
  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    debugPrint('🗑️ REMOVING TOKEN');
    await prefs.remove(_tokenKey);
  }

  /// Clear all auth data
  static Future<void> clearAllAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    debugPrint('🗑️ CLEARING ALL AUTH DATA');
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    debugPrint('✅ ALL AUTH DATA CLEARED');
  }
}
