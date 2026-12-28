class ProfileFailure implements Exception {
  final String message;
  final String? code;

  const ProfileFailure(this.message, {this.code});

  @override
  String toString() => message;
}
