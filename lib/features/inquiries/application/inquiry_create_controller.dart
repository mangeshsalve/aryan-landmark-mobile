import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import '../data/models/create_inquiry_request.dart';
import 'inquiries_controller.dart';
import 'inquiry_create_state.dart';

/// Owns the create-inquiry submission state (CLAUDE.md Phase 6 section
/// 13) — mirrors `PropertyCreateController`. On success, refreshes the
/// inquiry list. There is no draft/unsubmitted concept — the created
/// inquiry uses whatever status the backend assigns; `submittedAt` stays
/// null until a separate Submit action.
class InquiryCreateController extends Notifier<InquiryCreateState> {
  @override
  InquiryCreateState build() => const InquiryCreateState();

  Future<bool> submit(CreateInquiryRequest request) async {
    state = const InquiryCreateState(status: InquiryCreateStatus.submitting);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      final inquiry = await repository.create(request);
      state = InquiryCreateState(status: InquiryCreateStatus.success, createdInquiry: inquiry);
      ref.read(inquiriesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = InquiryCreateState(status: InquiryCreateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = InquiryCreateState(status: InquiryCreateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final inquiryCreateControllerProvider = NotifierProvider<InquiryCreateController, InquiryCreateState>(
  InquiryCreateController.new,
);
