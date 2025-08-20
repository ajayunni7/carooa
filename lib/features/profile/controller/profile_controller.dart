import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_state.dart';

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController() : super(ProfileState.initial());

  void setProfile(String name, String email, String phone) {
    state = state.copyWith(name: name, email: email, phone: phone);
  }

  void logout() {
    state = ProfileState.initial();
  }
}

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>(
      (ref) => ProfileController(),
    );
