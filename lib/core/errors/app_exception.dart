/// A sanitized, user-facing application error.
///
/// Every failure surfaced to the UI must be an [AppException] carrying a
/// message that is safe to display (never a raw stack trace, exception
/// class name, or backend internals — see CLAUDE.md section 14/17).
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// No network connectivity, or the request timed out.
final class NetworkException extends AppException {
  const NetworkException([super.message = 'No internet connection. Please check your network and try again.']);
}

/// The server took too long to respond.
final class TimeoutException extends AppException {
  const TimeoutException([super.message = 'The request timed out. Please try again.']);
}

/// Authentication is missing or no longer valid (HTTP 401).
final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Your session has expired. Please sign in again.']);
}

/// The authenticated user is not allowed to perform this action (HTTP 403).
final class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'You do not have permission to do that.']);
}

/// The requested resource does not exist (HTTP 404).
final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'The requested item could not be found.']);
}

/// Request validation failed (HTTP 400/422).
final class ValidationException extends AppException {
  const ValidationException(super.message, {this.details = const []});

  /// Field-level validation details, as returned by the backend's
  /// `error.details` array, when present.
  final List<String> details;
}

/// A backend-reported error that doesn't map to a more specific case above.
/// Carries the backend's error `code` for callers that need to branch on it.
final class ApiException extends AppException {
  const ApiException(super.message, {required this.code, this.statusCode, this.requestId});

  final String code;
  final int? statusCode;
  final String? requestId;
}

/// Anything unexpected. Never shows internal detail to the user.
final class UnknownException extends AppException {
  const UnknownException([super.message = 'Something went wrong. Please try again.']);
}
