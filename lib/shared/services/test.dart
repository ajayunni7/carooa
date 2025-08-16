// File: lib/shared/utils/network_helper.dart
import 'dart:io';
import 'package:flutter/foundation.dart';

class NetworkHelper {
  static String get baseUrl {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:8000/api';
    } else if (Platform.isIOS) {
      // Try different localhost configurations for iOS
      if (kDebugMode) {
        // For iOS Simulator, try these in order:
        return 'http://127.0.0.1:8000/api'; // Primary
        // Alternative URLs to try if the above fails:
        // return 'http://localhost:8000/api';
        // return 'http://0.0.0.0:8000/api';
        // return 'http://YOUR_LOCAL_IP:8000/api'; // Replace with your actual local IP
      } else {
        // For production/release builds
        return 'https://your-production-api.com/api';
      }
    } else {
      throw UnsupportedError("Unsupported platform");
    }
  }

  // Method to test different URLs if one fails
  static Future<String> findWorkingUrl() async {
    final urls = [
      'http://127.0.0.1:8000/api',
      'http://localhost:8000/api',
      'http://0.0.0.0:8000/api',
    ];

    for (final url in urls) {
      try {
        final client = HttpClient();
        final request = await client.getUrl(
          Uri.parse('$url/products/products/'),
        );
        request.headers.set('Accept', 'application/json');

        final response = await request.close();
        await response.drain(); // Consume the response
        client.close();

        if (response.statusCode == 200) {
          debugPrint('Working URL found: $url');
          return url;
        }
      } catch (e) {
        debugPrint('Failed to connect to $url: $e');
        continue;
      }
    }

    throw Exception('No working URL found. Make sure your backend is running.');
  }

  // Get your local IP address for debugging
  static Future<String?> getLocalIPAddress() async {
    try {
      for (var interface in await NetworkInterface.list()) {
        for (var addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            debugPrint('Local IP: ${addr.address}');
            return addr.address;
          }
        }
      }
    } catch (e) {
      debugPrint('Error getting local IP: $e');
    }
    return null;
  }
}
