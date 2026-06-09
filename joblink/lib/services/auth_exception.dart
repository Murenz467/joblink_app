class AuthException implements Exception {
  AuthException(
    this.message, {
    this.needsVerification = false,
    this.email,
  });

  final String message;
  final bool needsVerification;
  final String? email;

  @override
  String toString() => message;
}
