import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../follow_ups/application/today_follow_ups_controller.dart';
import '../data/inquiry_repository.dart';
import 'inquiries_controller.dart';
import 'inquiry_delete_state.dart';

/// Owns `DELETE /inquiries/{id}` (CLAUDE.md Phase 18B Part 5). ADMIN-only
/// server-side; this controller does not duplicate that check — it's UX,
/// not the security boundary. On success, refreshes the inquiry list
/// (Part 5) and the dashboard's Today's Follow-ups (Part 8) — the backend
/// cascade-deletes this inquiry's follow-ups, and a plain refresh through
/// the already-existing list controller is enough to stop them appearing;
/// no manual client-side filtering.
class InquiryDeleteController extends Notifier<InquiryDeleteState> {
  @override
  InquiryDeleteState build() => const InquiryDeleteState();

  Future<bool> delete(String inquiryId) async {
    if (state.status == InquiryDeleteStatus.deleting) return false;
    state = const InquiryDeleteState(status: InquiryDeleteStatus.deleting);
    try {
      await ref.read(inquiryRepositoryProvider).delete(inquiryId);
      state = const InquiryDeleteState();
      ref.read(inquiriesControllerProvider.notifier).refresh();
      ref.read(todayFollowUpsControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = InquiryDeleteState(status: InquiryDeleteStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = InquiryDeleteState(status: InquiryDeleteStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final inquiryDeleteControllerProvider = NotifierProvider<InquiryDeleteController, InquiryDeleteState>(
  InquiryDeleteController.new,
);
