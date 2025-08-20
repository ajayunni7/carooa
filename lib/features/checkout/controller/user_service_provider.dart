// Add this to your existing provider file (likely where paymentServiceProvider is defined)
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/features/auth/data/models/user_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userServiceProvider = Provider<UserService>((ref) {
  return UserService();
});

class UserService {
  Future<UserModel> getCurrentUser() async {
    final user = await StorageService.getUser();
    if (user == null) {
      throw Exception('No user found. Please login first.');
    }
    return user;
  }

  // In your UserService
  Future<Map<String, String>> getCurrentUserInfo() async {
    try {
      final user = await getCurrentUser();

      // Debug what's in the user object
      print('🔍 User object phone field: ${user.phone}');

      return {
        'name': user.username ?? 'Customer',
        'email': user.email ?? '',
        'phone': user.phone ?? '', // Make sure this field exists and has data
      };
    } catch (e) {
      print('Error getting user info: $e');
      throw Exception('Unable to get user information. Please login again.');
    }
  }
}
