class VerificationResult {
  final bool ok;
  final String reason;
  final String? message;

  VerificationResult({required this.ok, required this.reason, this.message});

  factory VerificationResult.success([String? message]) =>
      VerificationResult(ok: true, reason: 'success', message: message);

  factory VerificationResult.notStudent() =>
      VerificationResult(ok: false, reason: 'not_student', message: 'El email no requiere verificación específica.');

  factory VerificationResult.alreadyVerified() =>
      VerificationResult(ok: false, reason: 'already_verified', message: 'El correo ya está verificado.');

  factory VerificationResult.error(String message) =>
      VerificationResult(ok: false, reason: 'error', message: message);
}
