import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import 'inquiries_controller.dart';
import 'inquiry_detail_controller.dart';
import 'inquiry_submit_state.dart';

/// Owns `POST /inquiries/{id}/submit` (CLAUDE.md Phase 6 sections 3, 18,
/// 19). `submittedAt` is never set locally before the backend responds —
/// on success the shared detail state is reloaded from
/// `GET /inquiries/{id}` so the displayed value is always the backend's.
///
/// If the backend rejects submission (409 already submitted, or 422 —
/// ADMIN-created inquiry missing a required RECORDING attachment), the
/// sanitized message from [ErrorMapper] is surfaced as-is; this
/// controller never tries to evaluate the recording rule itself.
class InquirySubmitController extends Notifier<InquirySubmitState> {
  @override
  InquirySubmitState build() => const InquirySubmitState();

  Future<bool> submit(String inquiryId) async {
    state = const InquirySubmitState(status: InquirySubmitStatus.submitting);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      await repository.submit(inquiryId);
      state = const InquirySubmitState(status: InquirySubmitStatus.success);
      await ref.read(inquiryDetailControllerProvider.notifier).load(inquiryId);
      ref.read(inquiriesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = InquirySubmitState(status: InquirySubmitStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = InquirySubmitState(status: InquirySubmitStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final inquirySubmitControllerProvider = NotifierProvider<InquirySubmitController, InquirySubmitState>(
  InquirySubmitController.new,
);
