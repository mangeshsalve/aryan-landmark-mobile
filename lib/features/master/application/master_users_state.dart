import '../../auth/data/models/app_user.dart';
import '../data/models/managed_user.dart';

enum MasterUsersStatus { loading, data, empty, error }

class MasterUsersState {
  const MasterUsersState({
    this.status = MasterUsersStatus.loading,
    this.users = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.searchQuery = '',
    this.roleFilter,
    this.statusFilter,
    this.errorMessage,
  });

  final MasterUsersStatus status;
  final List<ManagedUser> users;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String searchQuery;
  final AppUserRole? roleFilter;
  final ApplicationUserStatus? statusFilter;
  final String? errorMessage;
}
