import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import 'inquiry_detail_controller.dart';
import 'inquiry_public_toggle_state.dart';

/// Owns `PATCH /inquiries/{id}/public` (CLAUDE.md Phase 6 section 22).
/// This is `inquiry.isPublic`, a separate concept from `property.isPublic`
/// — no relationship is assumed between the two. The endpoint's success
/// response has no documented body, so the shared detail state is
/// reloaded from `GET /inquiries/{id}` afterward for the authoritative
/// value rather than guessing the response shape.
class InquiryPublicToggleController extends Notifier<InquiryPublicToggleState> {
  @override
  InquiryPublicToggleState build() => const InquiryPublicToggleState();

  Future<bool> submit(String inquiryId, bool isPublic) async {
    state = const InquiryPublicToggleState(status: InquiryPublicToggleStatus.submitting);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      await repository.setPublic(inquiryId, isPublic);
      state = const InquiryPublicToggleState();
      await ref.read(inquiryDetailControllerProvider.notifier).load(inquiryId);
      return true;
    } on AppException catch (e) {
      state = InquiryPublicToggleState(status: InquiryPublicToggleStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = InquiryPublicToggleState(status: InquiryPublicToggleStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final inquiryPublicToggleControllerProvider = NotifierProvider<InquiryPublicToggleController, InquiryPublicToggleState>(
  InquiryPublicToggleController.new,
);
