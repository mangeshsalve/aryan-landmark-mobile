import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';

/// Uploads raw file bytes directly to a Cloudflare R2 presigned URL.
///
/// Deliberately a bare `Dio()` instance with NO interceptors — the
/// existing `ApiClient`'s `AuthInterceptor` must never attach the
/// application JWT to this request; the presigned URL already carries its
/// own authorization (CLAUDE.md Phase 7 sections 3, 20, 24). This is not a
/// second general-purpose HTTP client: it only ever performs this one
/// external PUT, never talks to the backend, and has no base URL/headers.
class R2Uploader {
  final _dio = Dio();

  /// Throws an [AppException] on failure. R2 doesn't return the backend's
  /// JSON error envelope (it's a different provider, typically XML on
  /// error), so failures here are deliberately not run through
  /// [ErrorMapper] — they're converted directly into a sanitized message,
  /// never exposing the raw R2 response (CLAUDE.md section 22).
  Future<void> upload({
    required String uploadUrl,
    required Uint8List bytes,
    required String mimeType,
    void Function(int sent, int total)? onProgress,
  }) async {
    // Diagnostic only — the R2 hostname (never the full presigned URL,
    // which carries the signature/credentials as query parameters).
    final host = Uri.tryParse(uploadUrl)?.host ?? 'unknown-host';
    if (kDebugMode) {
      debugPrint('[R2] PUT $host — mimeType=$mimeType, bytes=${bytes.length}');
    }

    try {
      await _dio.put(
        uploadUrl,
        data: bytes,
        options: Options(
          headers: {
            'Content-Type': mimeType,
            Headers.contentLengthHeader: bytes.length,
          },
          responseType: ResponseType.plain,
        ),
        onSendProgress: onProgress,
      );
      if (kDebugMode) {
        debugPrint('[R2] PUT $host succeeded');
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[R2] PUT $host failed — dioType=${e.type}, status=${e.response?.statusCode}, '
          'underlyingType=${e.error?.runtimeType}, underlying=${e.error ?? e.message}',
        );
      }
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw const TimeoutException('The upload timed out. Please try again.');
        case DioExceptionType.connectionError:
          // A connectionError means the PUT never reached R2 at all (DNS,
          // TCP, or TLS failure to this specific host) — it is NOT the
          // same thing as "no internet", which is what a generic
          // NetworkException() implies. The device/app may have working
          // connectivity to the backend while still failing to reach a
          // different host, so the message is scoped to storage rather
          // than making a blanket connectivity claim.
          throw const NetworkException(
            'Could not connect to file storage to upload this file. Please check your connection and try again.',
          );
        default:
          throw const UnknownException('Could not upload the file to storage. Please try again.');
      }
    }
  }
}

final r2UploaderProvider = Provider<R2Uploader>((ref) => R2Uploader());
