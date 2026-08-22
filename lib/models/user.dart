class User {
  final String id;
  final String name;
  final String email;
  final double balance;
  final String? profilePictureUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.balance = 0.0,
    this.profilePictureUrl,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    double? balance,
    String? profilePictureUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      balance: balance ?? this.balance,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
    );
  }
}
