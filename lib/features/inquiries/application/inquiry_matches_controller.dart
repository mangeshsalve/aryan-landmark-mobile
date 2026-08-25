import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/inquiry_repository.dart';
import 'inquiry_matches_state.dart';

/// Fetches `GET /inquiries/{inquiryId}/matches` on demand (via [load],
/// called with the id from the route/detail context — CLAUDE.md Phase 12
/// Part 7) rather than auto-loading alongside inquiry detail, since
/// finding matches is an explicit user action, not something every
/// inquiry-detail view needs.
///
/// Results are displayed in the order the backend returns, re-sorted
/// defensively by the backend's own `matchingScore` descending — never
/// recalculated (Part 9/10).
class InquiryMatchesController extends Notifier<InquiryMatchesState> {
  @override
  InquiryMatchesState build() => const InquiryMatchesState();

  Future<void> load(String inquiryId) async {
    state = const InquiryMatchesState(status: InquiryMatchesStatus.loading);
    try {
      final repository = ref.read(inquiryRepositoryProvider);
      final matches = await repository.getMatches(inquiryId);
      matches.sort((a, b) => b.matchingScore.compareTo(a.matchingScore));
      state = InquiryMatchesState(
        status: matches.isEmpty ? InquiryMatchesStatus.empty : InquiryMatchesStatus.success,
        matches: matches,
      );
    } on AppException catch (e) {
      state = InquiryMatchesState(status: InquiryMatchesStatus.error, errorMessage: e.message);
    } catch (_) {
      state = InquiryMatchesState(status: InquiryMatchesStatus.error, errorMessage: const UnknownException().message);
    }
  }
}

final inquiryMatchesControllerProvider = NotifierProvider<InquiryMatchesController, InquiryMatchesState>(
  InquiryMatchesController.new,
);
