import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/follow_up_repository.dart';
import '../data/models/update_follow_up_request.dart';
import 'follow_up_update_state.dart';
import 'inquiry_follow_ups_controller.dart';
import 'today_follow_ups_controller.dart';

/// Owns the update-follow-up submission state — the Edit Follow-up form
/// (including completing a follow-up by setting status=COMPLETED — there
/// is no separate "complete" endpoint) and the quick "Mark Complete"
/// action share this one `PATCH /inquiries/{inquiryId}/follow-ups/{id}`
/// operation (CLAUDE.md Phase 16 Part 5). On success, reloads the
/// inquiry's follow-up list and refreshes the dashboard's Today's
/// Follow-ups.
class FollowUpUpdateController extends Notifier<FollowUpUpdateState> {
  @override
  FollowUpUpdateState build() => const FollowUpUpdateState();

  Future<bool> submit(String inquiryId, String followUpId, UpdateFollowUpRequest request) async {
    state = FollowUpUpdateState(status: FollowUpUpdateStatus.submitting, targetFollowUpId: followUpId);
    try {
      final repository = ref.read(followUpRepositoryProvider);
      final followUp = await repository.update(inquiryId, followUpId, request);
      state = FollowUpUpdateState(
        status: FollowUpUpdateStatus.success,
        targetFollowUpId: followUpId,
        updatedFollowUp: followUp,
      );
      await ref.read(inquiryFollowUpsControllerProvider.notifier).load(inquiryId);
      ref.read(todayFollowUpsControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = FollowUpUpdateState(status: FollowUpUpdateStatus.error, targetFollowUpId: followUpId, errorMessage: e.message);
      return false;
    } catch (_) {
      state = FollowUpUpdateState(
        status: FollowUpUpdateStatus.error,
        targetFollowUpId: followUpId,
        errorMessage: const UnknownException().message,
      );
      return false;
    }
  }
}

final followUpUpdateControllerProvider = NotifierProvider<FollowUpUpdateController, FollowUpUpdateState>(
  FollowUpUpdateController.new,
);
