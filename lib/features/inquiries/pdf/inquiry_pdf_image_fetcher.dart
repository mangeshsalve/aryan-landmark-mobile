import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Downloads raw bytes from a backend-provided attachment/photo `fileUrl`
/// for embedding in the generated Inquiry PDF (CLAUDE.md Phase 17A Part 4).
///
/// Deliberately a bare `Dio()` instance with no interceptors — mirrors
/// `R2Uploader` (attachments/data/r2_uploader.dart): these URLs are
/// already fully authorized (presigned or public Cloudflare R2 links), so
/// the backend `ApiClient`'s auth header must never be attached here. Not
/// a general-purpose HTTP client — it only ever performs this one kind of
/// external GET.
class InquiryPdfImageFetcher {
  final _dio = Dio();

  /// Returns `null` on any failure (timeout, network error, non-200,
  /// etc.) — a photo that can't be downloaded must never fail the whole
  /// PDF export (CLAUDE.md Phase 17A Part 4).
  Future<Uint8List?> fetch(String url) async {
    try {
      final response = await _dio.get<List<int>>(
        url,
        options: Options(
          responseType: ResponseType.bytes,
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      final data = response.data;
      if (data == null) return null;
      return Uint8List.fromList(data);
    } catch (_) {
      return null;
    }
  }
}

final inquiryPdfImageFetcherProvider = Provider<InquiryPdfImageFetcher>((ref) => InquiryPdfImageFetcher());
