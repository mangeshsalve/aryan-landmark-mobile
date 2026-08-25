import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import '../data/models/update_inquiry_request.dart';
import 'inquiries_controller.dart';
import 'inquiry_detail_controller.dart';
import 'inquiry_update_state.dart';

/// Owns the update-inquiry submission state (CLAUDE.md Phase 6 section
/// 17). On success, refreshes both the shared detail state and the list.
class InquiryUpdateController extends Notifier<InquiryUpdateState> {
  @override
  InquiryUpdateState build() => const InquiryUpdateState();

  Future<bool> submit(String inquiryId, UpdateInquiryRequest request) async {
    state = const InquiryUpdateState(status: InquiryUpdateStatus.submitting);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      await repository.update(inquiryId, request);
      state = const InquiryUpdateState(status: InquiryUpdateStatus.success);
      await ref.read(inquiryDetailControllerProvider.notifier).load(inquiryId);
      ref.read(inquiriesControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = InquiryUpdateState(status: InquiryUpdateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = InquiryUpdateState(status: InquiryUpdateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final inquiryUpdateControllerProvider = NotifierProvider<InquiryUpdateController, InquiryUpdateState>(
  InquiryUpdateController.new,
);
