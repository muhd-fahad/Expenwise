class UserProfile {
  final String uid;
  final String displayName;
  final String? email;
  final String? photoUrl;
  final String currencyCode;
  final bool currencyLocked;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    required this.currencyCode,
    this.currencyLocked = false,
    required this.createdAt,
    required this.updatedAt,
  });
}
