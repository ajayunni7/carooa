// // Test screen to manually update and test the new token
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:caracess/features/auth/presentation/providers/auth_provider.dart';
// import 'package:caracess/shared/services/api_service.dart';
// import 'package:caracess/shared/services/storage_service.dart';
// import 'package:caracess/features/wishlist/data/services/wishlist_service.dart';
// import 'package:dio/dio.dart';

// class TestTokenScreen extends ConsumerStatefulWidget {
//   const TestTokenScreen({super.key});

//   @override
//   ConsumerState<TestTokenScreen> createState() => _TestTokenScreenState();
// }

// class _TestTokenScreenState extends ConsumerState<TestTokenScreen> {
//   final String newToken =
//       "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxNzU0MzM2NzI2LCJpYXQiOjE3NTQzMzYxMjYsImp0aSI6IjZjN2Y0OGIxNTExYzRiYzJhNzBhNDJhODU4Y2Q4NTcwIiwidXNlcl9pZCI6M30.XFe4TlVco14KVO0hj9nSijjjWJ7nKO_oVZ5SCo6VSGA";

//   final String refreshToken =
//       "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoicmVmcmVzaCIsImV4cCI6MTc1NDQyMTc2MCwiaWF0IjoxNzU0MzM1MzYwLCJqdGkiOiIyNjc5ZTJmYWM0M2M0MjA4YjY3NjNmODQxZmU0MDlmZSIsInVzZXJfaWQiOjN9.7AdNbOn2DAH3r7KKizFBnmdVookOhso9CCqg9qs8_8s";

//   List<String> testResults = [];

//   void addResult(String result) {
//     setState(() {
//       testResults.insert(
//         0,
//         '${DateTime.now().toLocal().toString().substring(11, 19)}: $result',
//       );
//     });
//   }

//   Future<void> updateToken() async {
//     try {
//       addResult('🔄 Updating access token...');
//       await ref.read(authProvider.notifier).updateWithFreshToken(newToken);
//       addResult('✅ Access token updated successfully!');

//       // Also save the refresh token
//       addResult('🔄 Saving refresh token...');
//       await StorageService.saveRefreshToken(refreshToken);
//       addResult('✅ Refresh token saved successfully!');

//       addResult('🎉 Both tokens updated! You can now use the wishlist.');
//     } catch (e) {
//       addResult('❌ Token update failed: $e');
//     }
//   }

//   Future<void> testAllAPIs() async {
//     addResult('🧪 Testing all API endpoints...');

//     try {
//       final apiService = ApiService();
//       await apiService.testAllEndpoints();
//       addResult('✅ API endpoints test completed - check logs');
//     } catch (e) {
//       addResult('❌ API test failed: $e');
//     }
//   }

//   Future<void> testWishlistAPI() async {
//     addResult('❤️ Testing wishlist API...');

//     try {
//       final dio = Dio(BaseOptions(baseUrl: 'http://127.0.0.1:8000'));
//       final wishlistService = WishlistService(dio);

//       await wishlistService.testWithCurrentToken();
//       final wishlistItems = await wishlistService.fetchWishlist();
//       addResult('✅ Wishlist API works! Found ${wishlistItems.length} items');
//     } catch (e) {
//       addResult('❌ Wishlist API failed: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final authState = ref.watch(authProvider);

//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Token Test Screen'),
//         backgroundColor: Colors.blue,
//         foregroundColor: Colors.white,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Token info
//             Card(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'New Token:',
//                       style: TextStyle(fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       '${newToken.substring(0, 50)}...',
//                       style: const TextStyle(
//                         fontFamily: 'monospace',
//                         fontSize: 12,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'Current Auth Status: ${authState.isAuthenticated ? "Authenticated" : "Not Authenticated"}',
//                     ),
//                     if (authState.user != null)
//                       Text(
//                         'User: ${authState.user!.username} (${authState.user!.email})',
//                       ),
//                     if (authState.error != null)
//                       Text(
//                         'Error: ${authState.error}',
//                         style: const TextStyle(color: Colors.red),
//                       ),
//                   ],
//                 ),
//               ),
//             ),

//             const SizedBox(height: 16),

//             // Test buttons
//             ElevatedButton(
//               onPressed: authState.isLoading ? null : updateToken,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//               ),
//               child:
//                   authState.isLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : const Text('1. Update with Fresh Token'),
//             ),

//             const SizedBox(height: 8),

//             ElevatedButton(
//               onPressed: testAllAPIs,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.blue,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('2. Test All API Endpoints'),
//             ),

//             const SizedBox(height: 8),

//             ElevatedButton(
//               onPressed: testWishlistAPI,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.purple,
//                 foregroundColor: Colors.white,
//               ),
//               child: const Text('3. Test Wishlist API Specifically'),
//             ),

//             const SizedBox(height: 16),

//             // Results
//             const Text(
//               'Test Results:',
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//             ),
//             const SizedBox(height: 8),

//             Expanded(
//               child: Container(
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child:
//                     testResults.isEmpty
//                         ? const Center(child: Text('No test results yet'))
//                         : ListView.builder(
//                           padding: const EdgeInsets.all(8),
//                           itemCount: testResults.length,
//                           itemBuilder: (context, index) {
//                             final result = testResults[index];
//                             Color textColor = Colors.black;
//                             if (result.contains('❌')) textColor = Colors.red;
//                             if (result.contains('✅')) textColor = Colors.green;
//                             if (result.contains('🔄'))
//                               textColor = Colors.orange;

//                             return Padding(
//                               padding: const EdgeInsets.symmetric(vertical: 2),
//                               child: Text(
//                                 result,
//                                 style: TextStyle(
//                                   color: textColor,
//                                   fontFamily: 'monospace',
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             );
//                           },
//                         ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
