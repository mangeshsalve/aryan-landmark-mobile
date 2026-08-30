import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../../auth/data/models/app_user.dart';
import '../application/master_user_update_controller.dart';
import '../application/master_user_update_state.dart';
import '../application/master_users_controller.dart';
import '../application/master_users_state.dart';
import '../data/models/managed_user.dart';
import '../data/models/update_application_user_request.dart';
import 'widgets/master_user_list_tile.dart';

/// MASTER's ADMIN/EMPLOYEE user list. Backed by the documented
/// `GET /master/users` (page, pageSize, role, status, search — CLAUDE.md
/// Phase 15B Part 5).
class MasterUsersScreen extends ConsumerStatefulWidget {
  const MasterUsersScreen({super.key});

  @override
  ConsumerState<MasterUsersScreen> createState() => _MasterUsersScreenState();
}

class _MasterUsersScreenState extends ConsumerState<MasterUsersScreen> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(masterUsersControllerProvider.notifier).loadMore();
    }
  }

  Future<void> _toggleStatus(ManagedUser user) async {
    final targetActive = user.status != ApplicationUserStatus.active;
    final action = targetActive ? 'Activate' : 'Deactivate';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$action ${user.name}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(action)),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final newStatus = targetActive ? ApplicationUserStatus.active : ApplicationUserStatus.inactive;
    final success = await ref.read(masterUserUpdateControllerProvider.notifier).submit(
          user.id,
          UpdateApplicationUserRequest(status: newStatus),
        );
    if (!mounted) return;
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${user.name} ${targetActive ? 'activated' : 'deactivated'}')));
    } else {
      final message = ref.read(masterUserUpdateControllerProvider).errorMessage ?? 'Could not update this user.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(masterUsersControllerProvider);
    final controller = ref.read(masterUsersControllerProvider.notifier);
    final updateState = ref.watch(masterUserUpdateControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              textInputAction: TextInputAction.search,
              decoration: const InputDecoration(
                hintText: 'Search users',
                prefixIcon: Icon(Icons.search),
                isDense: true,
                border: OutlineInputBorder(),
              ),
              onChanged: controller.search,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<AppUserRole?>(
                    initialValue: state.roleFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Role', isDense: true, border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All roles')),
                      DropdownMenuItem(value: AppUserRole.admin, child: Text('Admin')),
                      DropdownMenuItem(value: AppUserRole.employee, child: Text('Employee')),
                    ],
                    onChanged: controller.setRoleFilter,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<ApplicationUserStatus?>(
                    initialValue: state.statusFilter,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Status', isDense: true, border: OutlineInputBorder()),
                    items: const [
                      DropdownMenuItem(value: null, child: Text('All statuses')),
                      DropdownMenuItem(value: ApplicationUserStatus.active, child: Text('Active')),
                      DropdownMenuItem(value: ApplicationUserStatus.inactive, child: Text('Inactive')),
                      DropdownMenuItem(value: ApplicationUserStatus.blocked, child: Text('Blocked')),
                    ],
                    onChanged: controller.setStatusFilter,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildBody(context, state, controller, updateState)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(RoutePaths.createMasterUser),
        icon: const Icon(Icons.person_add_alt),
        label: const Text('Add User'),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    MasterUsersState state,
    MasterUsersController controller,
    MasterUserUpdateState updateState,
  ) {
    switch (state.status) {
      case MasterUsersStatus.loading:
        return const LoadingView();
      case MasterUsersStatus.error:
        return ErrorView(message: state.errorMessage ?? 'Something went wrong.', onRetry: controller.refresh);
      case MasterUsersStatus.empty:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: EmptyView(
                  message: state.searchQuery.isEmpty ? 'No users yet.' : 'No users match "${state.searchQuery}".',
                ),
              ),
            ],
          ),
        );
      case MasterUsersStatus.data:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.separated(
            controller: _scrollController,
            itemCount: state.users.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= state.users.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final user = state.users[index];
              final isToggling =
                  updateState.status == MasterUserUpdateStatus.submitting && updateState.targetUserId == user.id;
              return MasterUserListTile(
                user: user,
                isTogglingStatus: isToggling,
                onTap: () => context.push(RoutePaths.editMasterUser(user.id), extra: user),
                onToggleStatus: () => _toggleStatus(user),
              );
            },
          ),
        );
    }
  }
}
