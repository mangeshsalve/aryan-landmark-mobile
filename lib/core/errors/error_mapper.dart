import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Converts transport-level errors (Dio) and backend error envelopes into
/// sanitized [AppException]s the UI can display directly.
///
/// The backend's error envelope (docs/backend-api-reference/api-conventions.md):
///   {"success":false,"error":{"code":"VALIDATION_ERROR","message":"...","details":[]},"requestId":"..."}
abstract final class ErrorMapper {
  static AppException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.cancel:
        return const UnknownException('Request was cancelled.');
      case DioExceptionType.badCertificate:
        return const NetworkException('A secure connection could not be established.');
      case DioExceptionType.badResponse:
        return _fromResponse(error);
      case DioExceptionType.unknown:
        return const NetworkException();
    }
  }

  static AppException _fromResponse(DioException error) {
    final statusCode = error.response?.statusCode;
    final body = error.response?.data;

    String? code;
    String? message;
    List<String> details = const [];
    String? requestId;

    if (body is Map<String, dynamic>) {
      final errorField = body['error'];
      if (errorField is Map<String, dynamic>) {
        code = errorField['code'] as String?;
        message = errorField['message'] as String?;
        final rawDetails = errorField['details'];
        if (rawDetails is List) {
          details = rawDetails.map((e) => e.toString()).toList();
        }
      }
      requestId = body['requestId'] as String?;
    }

    switch (statusCode) {
      case 400:
      case 422:
        return ValidationException(message ?? 'Please check the information you entered.', details: details);
      case 401:
        return UnauthorizedException(message ?? const UnauthorizedException().message);
      case 403:
        return ForbiddenException(message ?? const ForbiddenException().message);
      case 404:
        return NotFoundException(message ?? const NotFoundException().message);
      case 409:
        return ApiException(message ?? 'This conflicts with existing data.', code: code ?? 'CONFLICT', statusCode: statusCode, requestId: requestId);
      case 429:
        return ApiException(message ?? 'Too many requests. Please wait a moment and try again.', code: code ?? 'RATE_LIMITED', statusCode: statusCode, requestId: requestId);
      default:
        if (code != null || message != null) {
          return ApiException(message ?? 'Something went wrong. Please try again.', code: code ?? 'UNKNOWN', statusCode: statusCode, requestId: requestId);
        }
        return const UnknownException();
    }
  }
}
