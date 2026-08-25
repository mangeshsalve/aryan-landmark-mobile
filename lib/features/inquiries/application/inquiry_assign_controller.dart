import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import 'inquiries_controller.dart';
import 'inquiry_detail_controller.dart';
import 'inquiry_assign_state.dart';

/// Owns `POST /inquiries/{id}/assign` (CLAUDE.md Phase 6 section 20). The
/// backend performs all validation (valid APPLICATION_USER, ACTIVE
/// status, authorization) and records assignment history in the same
/// transaction — this controller does not duplicate any of that. On
/// success, reloads the shared detail state (which also refreshes
/// assignment history) and the list.
class InquiryAssignController extends Notifier<InquiryAssignState> {
  @override
  InquiryAssignState build() => const InquiryAssignState();

  Future<bool> submit(String inquiryId, {required String assignedToUserId, String? reason}) async {
    state = const InquiryAssignState(status: InquiryAssignStatus.submitting);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      await repository.assign(inquiryId, assignedToUserId: assignedToUserId, reason: reason);
      state = const InquiryAssignState(status: InquiryAssignStatus.success);
      await ref.read(inquiryDetailControllerProvider.notifier).load(inquiryId);
      ref.read(inquiriesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = InquiryAssignState(status: InquiryAssignStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = InquiryAssignState(status: InquiryAssignStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final inquiryAssignControllerProvider = NotifierProvider<InquiryAssignController, InquiryAssignState>(
  InquiryAssignController.new,
);
