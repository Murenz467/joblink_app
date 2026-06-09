class RegisterResult {
  const RegisterResult({
    required this.email,
    this.devVerificationCode,
    this.emailConfigured = false,
    this.emailSent = false,
  });

  final String email;
  final String? devVerificationCode;
  final bool emailConfigured;
  final bool emailSent;
}

class ResendResult {
  const ResendResult({
    required this.message,
    this.devVerificationCode,
    this.emailSent = false,
  });

  final String message;
  final String? devVerificationCode;
  final bool emailSent;
}
