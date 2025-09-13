import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  final Dio _dio;

  GoogleAuthService(this._dio);

  Future<Map<String, String>> signInWithGoogle() async {
    try {
      // Step 1: Google Sign-In
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);
      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        throw Exception("Google sign-in aborted");
      }

      final googleAuth = await googleUser.authentication;

      // Step 2: Sign in to Firebase
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      await FirebaseAuth.instance.signInWithCredential(credential);

      // Step 3: Get Firebase ID Token
      final idToken = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (idToken == null) {
        throw Exception("No ID token from Firebase");
      }

      // Step 4: Send ID token to backend
      final response = await _dio.post(
        "/api/auth/social_auth/",
        data: {"idToken": idToken},
      );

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
