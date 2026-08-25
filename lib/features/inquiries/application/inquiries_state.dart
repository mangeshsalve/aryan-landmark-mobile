import '../data/models/inquiry.dart';

enum InquiriesStatus { loading, data, empty, error }

class InquiriesState {
  const InquiriesState({
    this.status = InquiriesStatus.loading,
    this.inquiries = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.statusFilter,
    this.priorityFilter,
    this.assignedToMe = false,
    this.errorMessage,
  });

  final InquiriesStatus status;
  final List<Inquiry> inquiries;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final InquiryStatus? statusFilter;
  final InquiryPriority? priorityFilter;

  /// When true, the list is scoped to `assignedToUserId=<current user>` —
  /// sourced from auth state, never user-entered (CLAUDE.md Phase 10
  /// Part D).
  final bool assignedToMe;
  final String? errorMessage;
}
