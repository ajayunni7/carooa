import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_state.dart';

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController() : super(ProfileState.initial());

  void setProfile(String name, String email, String phone) {
    debugPrint('🏗️ ProfileController.setProfile called:');
    debugPrint('  - Name: "$name"');
    debugPrint('  - Email: "$email"');
    debugPrint('  - Phone: "$phone"');
    debugPrint('  - Phone length: ${phone.length}');
    debugPrint('  - Phone isEmpty: ${phone.isEmpty}');

    state = state.copyWith(name: name, email: email, phone: phone);

    debugPrint('✅ ProfileController state updated:');
    debugPrint('  - State Name: "${state.name}"');
    debugPrint('  - State Email: "${state.email}"');
    debugPrint('  - State Phone: "${state.phone}"');
  }

  void logout() {
    debugPrint('🚪 ProfileController.logout called');
    state = ProfileState.initial();
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>(
      (ref) => ProfileController(),
    );
