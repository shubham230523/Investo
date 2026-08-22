enum KYCStatus { verified, pending, rejected, notStarted }

class User {
  final String id;
  final String name;
  final String email;
  final String mobile;
  final double balance;
  final KYCStatus kycStatus;
  final String? profilePictureUrl;

  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    this.balance = 0.0,
    this.kycStatus = KYCStatus.notStarted,
    this.profilePictureUrl,
  });

  User copyWith({
    String? id,
    String? name,
    String? email,
    String? mobile,
    double? balance,
    KYCStatus? kycStatus,
    String? profilePictureUrl,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      mobile: mobile ?? this.mobile,
      balance: balance ?? this.balance,
      kycStatus: kycStatus ?? this.kycStatus,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
    );
  }
}
