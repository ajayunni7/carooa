class ProfileState {
  final bool isLoggedIn;
  final String name;
  final String email;

  const ProfileState({
    this.isLoggedIn = false,
    this.name = 'Vishnu',
    this.email = 'vishnu@gmail.com',
  });

  ProfileState copyWith({bool? isLoggedIn, String? name, String? email}) {
    return ProfileState(
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }
}
