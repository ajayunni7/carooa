class ProfileState {
  final bool isLoggedIn;
  final String name;
  final String email;
  final String phone;
  final String? profileImageUrl;

  const ProfileState({
    this.isLoggedIn = false,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.profileImageUrl,
  });

  factory ProfileState.initial() =>
      const ProfileState(
        isLoggedIn: false,
        name: '',
        email: '',
        phone: '',
        profileImageUrl: null,
      );

  ProfileState copyWith({
    bool? isLoggedIn,
    String? name,
    String? email,
    String? phone,
    String? profileImageUrl,
  }) {
    return ProfileState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    );
  }
}
