class AuthException implements Exception {
  final String message;
  AuthException(this.message);

  @override
  String toString() => message;
}

class PhoneNumberCheckException extends AuthException {
  PhoneNumberCheckException(super.message);
}

class OTPException extends AuthException {
  OTPException(super.message);
}

class OTPVerificationException extends AuthException {
  OTPVerificationException(super.message);
}
