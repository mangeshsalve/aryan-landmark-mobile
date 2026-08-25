import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/models/app_user.dart';
import '../data/inquiry_repository.dart';
import '../data/models/inquiry.dart';
import 'inquiries_state.dart';

/// Owns inquiry list state: status/priority filters, an "assigned to me"
/// toggle, pagination via documented `page`/`pageSize`, and
/// load/error/empty handling — mirrors `PropertiesController`'s pattern.
/// No search: `GET /inquiries` does not document a `search` parameter, so
/// none is implemented (CLAUDE.md Phase 6 section 9).
///
/// For an EMPLOYEE session, "assigned to me" defaults on — that's their
/// primary view of the workflow (CLAUDE.md Phase 10 Part E). ADMIN
/// defaults to the full list. Either role can toggle it. The id used is
/// always read from auth state, never user-entered (Part D).
class InquiriesController extends Notifier<InquiriesState> {
  static const _pageSize = 20;

  @override
  InquiriesState build() {
    final isEmployee = ref.read(authControllerProvider).user?.role == AppUserRole.employee;
    Future.microtask(() => _fetch(page: 1, assignedToMe: isEmployee));
    return InquiriesState(assignedToMe: isEmployee);
  }

  Future<void> refresh() => _fetch(page: 1);

  Future<void> loadMore() async {
    final current = state;
    if (current.status != InquiriesStatus.data || !current.hasMore || current.isLoadingMore) return;
    state = InquiriesState(
      status: current.status,
      inquiries: current.inquiries,
      page: current.page,
      hasMore: current.hasMore,
      isLoadingMore: true,
      statusFilter: current.statusFilter,
      priorityFilter: current.priorityFilter,
      assignedToMe: current.assignedToMe,
    );
    await _fetch(page: current.page + 1, append: true);
  }

  void setStatusFilter(InquiryStatus? status) => _fetch(page: 1, statusFilter: status, clearStatusFilter: status == null);

  void setPriorityFilter(InquiryPriority? priority) =>
      _fetch(page: 1, priorityFilter: priority, clearPriorityFilter: priority == null);

  void setAssignedToMe(bool value) => _fetch(page: 1, assignedToMe: value);

  Future<void> _fetch({
    required int page,
    bool append = false,
    InquiryStatus? statusFilter,
    bool clearStatusFilter = false,
    InquiryPriority? priorityFilter,
    bool clearPriorityFilter = false,
    bool? assignedToMe,
  }) async {
    final effectiveStatus = clearStatusFilter ? null : (statusFilter ?? state.statusFilter);
    final effectivePriority = clearPriorityFilter ? null : (priorityFilter ?? state.priorityFilter);
    final effectiveAssignedToMe = assignedToMe ?? state.assignedToMe;

    if (!append) {
      state = InquiriesState(
        status: InquiriesStatus.loading,
        statusFilter: effectiveStatus,
        priorityFilter: effectivePriority,
        assignedToMe: effectiveAssignedToMe,
      );
    }

    try {
      final repository = ref.read(inquiryRepositoryProvider);
      final currentUserId = ref.read(authControllerProvider).user?.id;
      final result = await repository.list(
        page: page,
        pageSize: _pageSize,
        status: effectiveStatus,
        priority: effectivePriority,
        assignedToUserId: effectiveAssignedToMe ? currentUserId : null,
      );
      final combined = append ? [...state.inquiries, ...result.inquiries] : result.inquiries;

      state = InquiriesState(
        status: combined.isEmpty ? InquiriesStatus.empty : InquiriesStatus.data,
        inquiries: combined,
        page: page,
        hasMore: result.pagination?.hasNextPage ?? false,
        statusFilter: effectiveStatus,
        priorityFilter: effectivePriority,
        assignedToMe: effectiveAssignedToMe,
      );
    } on AppException catch (e) {
      if (append) {
        state = InquiriesState(
          status: state.status,
          inquiries: state.inquiries,
          page: state.page,
          hasMore: state.hasMore,
          statusFilter: state.statusFilter,
          priorityFilter: state.priorityFilter,
          assignedToMe: state.assignedToMe,
        );
      } else {
        state = InquiriesState(
          status: InquiriesStatus.error,
          errorMessage: e.message,
          statusFilter: effectiveStatus,
          priorityFilter: effectivePriority,
          assignedToMe: effectiveAssignedToMe,
        );
      }
    } catch (_) {
      if (!append) {
        state = InquiriesState(
          status: InquiriesStatus.error,
          errorMessage: const UnknownException().message,
          statusFilter: effectiveStatus,
          priorityFilter: effectivePriority,
          assignedToMe: effectiveAssignedToMe,
        );
      }
    }
  }
}

final inquiriesControllerProvider = NotifierProvider<InquiriesController, InquiriesState>(InquiriesController.new);
