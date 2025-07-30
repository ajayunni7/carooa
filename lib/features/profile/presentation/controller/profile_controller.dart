import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'profile_state.dart';

final profileControllerProvider =
    StateNotifierProvider<ProfileController, ProfileState>(
      (ref) => ProfileController(),
    );

class ProfileController extends StateNotifier<ProfileState> {
  ProfileController() : super(const ProfileState());

  void login(String name, String email) {
    state = state.copyWith(isLoggedIn: true, name: name, email: email);
  }

  void logout() {
    state = const ProfileState();
  }
}
