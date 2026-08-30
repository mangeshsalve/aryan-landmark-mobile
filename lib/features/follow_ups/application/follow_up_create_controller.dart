import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/follow_up_repository.dart';
import '../data/models/create_follow_up_request.dart';
import 'follow_up_create_state.dart';
import 'inquiry_follow_ups_controller.dart';
import 'today_follow_ups_controller.dart';

/// Owns the create-follow-up submission state (CLAUDE.md Phase 16 Part 4).
/// On success, the newly created follow-up is the authoritative backend
/// response; the inquiry's follow-up list is reloaded so it appears
/// immediately, and the dashboard's Today's Follow-ups is refreshed in
/// case the new follow-up is scheduled for today.
class FollowUpCreateController extends Notifier<FollowUpCreateState> {
  @override
  FollowUpCreateState build() => const FollowUpCreateState();

  Future<bool> submit(String inquiryId, CreateFollowUpRequest request) async {
    state = const FollowUpCreateState(status: FollowUpCreateStatus.submitting);
    try {
      final repository = ref.read(followUpRepositoryProvider);
      final followUp = await repository.create(inquiryId, request);
      state = FollowUpCreateState(status: FollowUpCreateStatus.success, createdFollowUp: followUp);
      await ref.read(inquiryFollowUpsControllerProvider.notifier).load(inquiryId);
      ref.read(todayFollowUpsControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = FollowUpCreateState(status: FollowUpCreateStatus.error, errorMessage: e.message);
      return false;
    } catch (_) {
      state = FollowUpCreateState(status: FollowUpCreateStatus.error, errorMessage: const UnknownException().message);
      return false;
    }
  }
}

final followUpCreateControllerProvider = NotifierProvider<FollowUpCreateController, FollowUpCreateState>(
  FollowUpCreateController.new,
);
