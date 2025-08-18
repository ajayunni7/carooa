import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  final Dio _dio;

  GoogleAuthService(this._dio);

  Future<Map<String, String>> signInWithGoogle() async {
    try {
      // Step 0: Force complete sign out to clear old project data
      await FirebaseAuth.instance.signOut();

      // Step 1: Google Sign-In with forced account selection
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

      // Disconnect and clear all cached data
      await googleSignIn.signOut();
      await googleSignIn.disconnect();

      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception("Google sign-in aborted");
      }

      final googleAuth = await googleUser.authentication;

      // Step 2: Sign in to Firebase (this should now use the new project)
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      print("Signed in to Firebase project: ${userCredential.user?.uid}");

      // Step 3: Get Firebase ID Token (should now be from e-com-a0b84)
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken(
        true,
      ); // Force refresh
      if (idToken == null) {
        throw Exception("No ID token from Firebase");
      }

      print("New ID token obtained from current project");

      // Step 4: Configure backend URL based on platform
      String baseUrl;
      if (Platform.isAndroid) {
        // Android emulator uses 10.0.2.2 to access host machine
        baseUrl = "http://10.0.2.2:8000";
      } else if (Platform.isIOS) {
        // iOS simulator uses localhost directly
        baseUrl = "http://localhost:8000";
        // Alternative: baseUrl = "http://127.0.0.1:8000";
      } else {
        // Fallback for other platforms
        baseUrl = "http://localhost:8000";
      }

      print("Using backend URL: $baseUrl");

      // Step 5: Send ID token to backend
      print("Sending request to: $baseUrl/api/auth/social_auth/");
      print("ID Token length: ${idToken.length}");

      final response = await _dio.post(
        "$baseUrl/api/auth/social_auth/",
        data: FormData.fromMap({"idToken": idToken}), // Try as form data
        options: Options(
          validateStatus:
              (status) =>
                  status != null && status < 500, // Don't throw on 4xx errors
        ),
      );

      print("Response status: ${response.statusCode}");
      print("Response data: ${response.data}");

      if (response.statusCode == 200) {
        return {
          "access": response.data['access'],
          "refresh": response.data['refresh'],
        };
      } else {
        throw Exception(
          "Backend error (${response.statusCode}): ${response.data}",
        );
      }
    } catch (e, stackTrace) {
      print("Google Sign-In Error: $e");
      print("Stack trace: $stackTrace");
      rethrow;
    }
  }
}
