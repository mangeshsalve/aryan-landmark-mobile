import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import '../data/models/assignment.dart';
import 'inquiry_detail_state.dart';

/// Fetches a single inquiry via `GET /inquiries/{id}` — the route id is
/// authoritative; any `extra` passed from the list is only an optional
/// optimistic preview while this load is in flight (mirrors
/// `PropertyDetailController`, CLAUDE.md Phase 6 section 12).
///
/// Assignment history (`GET /inquiries/{id}/assignments`) is fetched
/// alongside the main detail as read-only, supplementary data — a failure
/// there doesn't block showing the inquiry itself.
class InquiryDetailController extends Notifier<InquiryDetailState> {
  @override
  InquiryDetailState build() => const InquiryDetailState();

  Future<void> load(String inquiryId) async {
    state = const InquiryDetailState(status: InquiryDetailStatus.loading);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      final inquiry = await repository.getById(inquiryId);
      final history = await _loadHistorySafely(inquiryId);
      state = InquiryDetailState(status: InquiryDetailStatus.success, inquiry: inquiry, assignmentHistory: history);
    } on NotFoundException catch (e) {
      state = InquiryDetailState(status: InquiryDetailStatus.notFound, errorMessage: e.message);
    } on AppException catch (e) {
      state = InquiryDetailState(status: InquiryDetailStatus.error, errorMessage: e.message);
    } catch (_) {
      state = InquiryDetailState(status: InquiryDetailStatus.error, errorMessage: const UnknownException().message);
    }
  }

  Future<List<Assignment>> _loadHistorySafely(String inquiryId) async {
    try {
      return await ref.read(inquiryRepositoryProvider).getAssignmentHistory(inquiryId);
    } catch (_) {
      return const [];
    }
  }
}

final inquiryDetailControllerProvider = NotifierProvider<InquiryDetailController, InquiryDetailState>(
  InquiryDetailController.new,
);
