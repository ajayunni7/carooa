import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:caracess/shared/services/storage_service.dart';
import 'package:caracess/shared/services/token_refresh_service.dart';

/// Widget to handle token expiration errors
class TokenExpiredHandler extends ConsumerWidget {
  final Widget child;
  final VoidCallback? onTokenExpired;

  const TokenExpiredHandler({
    super.key,
    required this.child,
    this.onTokenExpired,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return child;
  }

  /// Show token expired dialog
  static Future<void> showTokenExpiredDialog(BuildContext context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'Session Expired',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  height: 1.8,
                ),
              ),
            ],
          ),
          content: const Text(
            'Your session has expired. Please log in again to continue.',
          ),
          actions: [
            TextButton(
              onPressed: () async {
                // Clear all auth data
                await StorageService.clearAllAuthData();

                // Navigate to login screen
                if (context.mounted) {
                  context.go('/login');
                }
              },
              child: const Text('Login Again'),
            ),
          ],
        );
      },
    );
  }

  /// Handle token expiration error
  static Future<void> handleTokenExpiration(BuildContext context) async {
    try {
      // Try to refresh token first
      final tokenRefreshService = TokenRefreshService();
      final refreshed = await tokenRefreshService.checkAndRefreshToken();

      if (!refreshed) {
        // If refresh failed, show dialog
        await showTokenExpiredDialog(context);
      }
    } catch (e) {
      // If any error occurs, show dialog
      await showTokenExpiredDialog(context);
    }
  }
}

/// Error handler for API calls
class ApiErrorHandler {
  /// Handle API errors and show appropriate messages
  static Future<void> handleError(BuildContext context, dynamic error) async {
    if (error.toString().contains('401') ||
        error.toString().contains('Unauthorized') ||
        error.toString().contains('Token is expired')) {
      await TokenExpiredHandler.handleTokenExpiration(context);
    } else {
      // Show generic error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${error.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}




