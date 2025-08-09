class ProfileState {
  final bool isLoggedIn;
  final String name;
  final String email;
  final String phone;

  const ProfileState({
    this.isLoggedIn = false,
    this.name = '',
    this.email = '',
    this.phone = '',
  });

  factory ProfileState.initial() =>
      const ProfileState(isLoggedIn: false, name: '', email: '', phone: '');

  ProfileState copyWith({
    bool? isLoggedIn,
    String? name,
    String? email,
    String? phone,
  }) {
    return ProfileState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
    );
  }
}
