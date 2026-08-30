import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/follow_up_repository.dart';
import 'inquiry_follow_ups_state.dart';

/// Owns the currently-open inquiry's follow-up list — mirrors
/// `InquiryDetailController`'s "whichever inquiry is currently open"
/// pattern (not keyed per id) rather than introducing a new architecture
/// (CLAUDE.md Phase 16 Part 2).
class InquiryFollowUpsController extends Notifier<InquiryFollowUpsState> {
  @override
  InquiryFollowUpsState build() => const InquiryFollowUpsState();

  Future<void> load(String inquiryId) async {
    state = const InquiryFollowUpsState(status: InquiryFollowUpsStatus.loading);
    try {
      final repository = ref.read(followUpRepositoryProvider);
      final followUps = await repository.listForInquiry(inquiryId);
      state = InquiryFollowUpsState(
        status: followUps.isEmpty ? InquiryFollowUpsStatus.empty : InquiryFollowUpsStatus.data,
        followUps: followUps,
      );
    } on AppException catch (e) {
      state = InquiryFollowUpsState(status: InquiryFollowUpsStatus.error, errorMessage: e.message);
    } catch (_) {
      state = InquiryFollowUpsState(status: InquiryFollowUpsStatus.error, errorMessage: const UnknownException().message);
    }
  }
}

final inquiryFollowUpsControllerProvider = NotifierProvider<InquiryFollowUpsController, InquiryFollowUpsState>(
  InquiryFollowUpsController.new,
);
