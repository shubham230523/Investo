class User {
  final String id;
  final String name;
  final String email;
  final String? profilePictureUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    this.profilePictureUrl,
  });
}
