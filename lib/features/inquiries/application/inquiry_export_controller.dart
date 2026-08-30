import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../core/errors/app_exception.dart';
import '../../customers/data/customer_repository.dart';
import '../../customers/data/models/customer.dart';
import '../../follow_ups/data/models/follow_up.dart';
import '../data/models/inquiry.dart';
import '../pdf/inquiry_pdf_generator.dart';
import '../pdf/inquiry_pdf_image_fetcher.dart';
import 'inquiry_export_state.dart';

/// Generates and shares an Inquiry Report PDF (CLAUDE.md Phase 17A) —
/// entirely Flutter-side, from data already loaded for the Inquiry Detail
/// screen ([inquiry], [followUps]) plus one supplementary
/// `GET /customers/{id}` (an existing endpoint, not a new one) to fill in
/// address details the embedded customer summary doesn't carry. No new
/// backend endpoint, no backend changes.
class InquiryExportController extends Notifier<InquiryExportState> {
  @override
  InquiryExportState build() => const InquiryExportState();

  Future<bool> export({required Inquiry inquiry, required List<FollowUp> followUps}) async {
    if (state.status == InquiryExportStatus.generating) return false;
    state = const InquiryExportState(status: InquiryExportStatus.generating);

    try {
      final enrichedCustomer = await _fetchCustomerSafely(inquiry.customerId);
      final bytes = await buildInquiryPdf(
        inquiry: inquiry,
        followUps: followUps,
        enrichedCustomer: enrichedCustomer,
        imageFetcher: ref.read(inquiryPdfImageFetcherProvider),
      );

      await Printing.sharePdf(bytes: bytes, filename: _fileNameFor(inquiry));

      state = const InquiryExportState(status: InquiryExportStatus.idle);
      return true;
    } catch (_) {
      // Never surface the raw exception — PDF generation and platform
      // sharing failures are both reported the same sanitized way
      // (CLAUDE.md Phase 17A Part 6).
      state = InquiryExportState(
        status: InquiryExportStatus.error,
        errorMessage: const UnknownException('Could not generate the PDF. Please try again.').message,
      );
      return false;
    }
  }

  /// A failed lookup (e.g. the customer was deleted, or a network blip)
  /// must not fail the whole export — the report still generates using
  /// the customer summary fields already loaded on [inquiry].
  Future<Customer?> _fetchCustomerSafely(String? customerId) async {
    if (customerId == null) return null;
    try {
      return await ref.read(customerRepositoryProvider).getById(customerId);
    } catch (_) {
      return null;
    }
  }

  String _fileNameFor(Inquiry inquiry) {
    final sanitized = inquiry.inquiryNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return 'Inquiry_$sanitized.pdf';
  }
}

final inquiryExportControllerProvider = NotifierProvider<InquiryExportController, InquiryExportState>(
  InquiryExportController.new,
);
