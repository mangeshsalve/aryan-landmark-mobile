import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../auth/data/models/app_user.dart';
import '../data/master_user_repository.dart';
import '../data/models/managed_user.dart';
import 'master_users_state.dart';

/// Owns the MASTER user list state: search (debounced), role/status
/// filters, pagination via documented `page`/`pageSize`, and
/// load/error/empty handling (CLAUDE.md Phase 15B Part 5, mirroring
/// CustomersController's established pattern).
class MasterUsersController extends Notifier<MasterUsersState> {
  static const _pageSize = 20;
  static const _searchDebounce = Duration(milliseconds: 400);

  Timer? _debounce;

  @override
  MasterUsersState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => _fetch(page: 1));
    return const MasterUsersState();
  }

  Future<void> refresh() => _fetch(page: 1);

  Future<void> loadMore() async {
    final current = state;
    if (current.status != MasterUsersStatus.data || !current.hasMore || current.isLoadingMore) return;
    state = MasterUsersState(
      status: current.status,
      users: current.users,
      page: current.page,
      hasMore: current.hasMore,
      isLoadingMore: true,
      searchQuery: current.searchQuery,
      roleFilter: current.roleFilter,
      statusFilter: current.statusFilter,
    );
    await _fetch(page: current.page + 1, append: true);
  }

  void search(String query) {
    _debounce?.cancel();
    _debounce = Timer(_searchDebounce, () => _fetch(page: 1, searchQuery: query));
  }

  void setRoleFilter(AppUserRole? role) => _fetch(page: 1, roleFilter: role, roleFilterSet: true);

  void setStatusFilter(ApplicationUserStatus? status) => _fetch(page: 1, statusFilter: status, statusFilterSet: true);

  Future<void> _fetch({
    required int page,
    bool append = false,
    String? searchQuery,
    AppUserRole? roleFilter,
    bool roleFilterSet = false,
    ApplicationUserStatus? statusFilter,
    bool statusFilterSet = false,
  }) async {
    final effectiveSearch = searchQuery ?? state.searchQuery;
    final effectiveRole = roleFilterSet ? roleFilter : state.roleFilter;
    final effectiveStatus = statusFilterSet ? statusFilter : state.statusFilter;

    if (!append) {
      state = MasterUsersState(
        status: MasterUsersStatus.loading,
        searchQuery: effectiveSearch,
        roleFilter: effectiveRole,
        statusFilter: effectiveStatus,
      );
    }

    try {
      final repository = ref.read(masterUserRepositoryProvider);
      final result = await repository.list(
        page: page,
        pageSize: _pageSize,
        search: effectiveSearch,
        role: effectiveRole,
        status: effectiveStatus,
      );
      final List<ManagedUser> combined = append ? [...state.users, ...result.users] : result.users;

      state = MasterUsersState(
        status: combined.isEmpty ? MasterUsersStatus.empty : MasterUsersStatus.data,
        users: combined,
        page: page,
        hasMore: result.pagination?.hasNextPage ?? false,
        searchQuery: effectiveSearch,
        roleFilter: effectiveRole,
        statusFilter: effectiveStatus,
      );
    } on AppException catch (e) {
      if (append) {
        // Keep the already-loaded list visible; just stop the spinner so
        // the user can retry by scrolling again.
        state = MasterUsersState(
          status: state.status,
          users: state.users,
          page: state.page,
          hasMore: state.hasMore,
          searchQuery: state.searchQuery,
          roleFilter: state.roleFilter,
          statusFilter: state.statusFilter,
        );
      } else {
        state = MasterUsersState(
          status: MasterUsersStatus.error,
          errorMessage: e.message,
          searchQuery: effectiveSearch,
          roleFilter: effectiveRole,
          statusFilter: effectiveStatus,
        );
      }
    } catch (_) {
      if (!append) {
        state = MasterUsersState(
          status: MasterUsersStatus.error,
          errorMessage: const UnknownException().message,
          searchQuery: effectiveSearch,
          roleFilter: effectiveRole,
          statusFilter: effectiveStatus,
        );
      }
    }
  }
}

final masterUsersControllerProvider = NotifierProvider<MasterUsersController, MasterUsersState>(
  MasterUsersController.new,
);
