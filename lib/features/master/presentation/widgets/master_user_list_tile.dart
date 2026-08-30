import 'package:flutter/material.dart';

import '../../data/models/managed_user.dart';

/// One row in the Master user list: name, "ROLE • STATUS", and a quick
/// activate/deactivate action for the common ACTIVE/INACTIVE case
/// (CLAUDE.md Phase 15B Part 8). A BLOCKED user shows no quick action —
/// only the Edit User form's full status dropdown can change that.
class MasterUserListTile extends StatelessWidget {
  const MasterUserListTile({
    super.key,
    required this.user,
    required this.onTap,
    required this.onToggleStatus,
    required this.isTogglingStatus,
  });

  final ManagedUser user;
  final VoidCallback onTap;
  final VoidCallback onToggleStatus;
  final bool isTogglingStatus;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial = user.name.isNotEmpty ? user.name[0].toUpperCase() : '?';
    final status = user.status;

    return ListTile(
      leading: CircleAvatar(child: Text(initial)),
      title: Text(user.name),
      subtitle: Text('${user.role?.label ?? 'Unknown role'} • ${status?.label ?? 'Unknown status'}'),
      trailing: _buildTrailing(context, theme, status),
      onTap: onTap,
    );
  }

  Widget? _buildTrailing(BuildContext context, ThemeData theme, ApplicationUserStatus? status) {
    if (status != ApplicationUserStatus.active && status != ApplicationUserStatus.inactive) {
      return const Icon(Icons.chevron_right);
    }
    if (isTogglingStatus) {
      return const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5));
    }
    final isActive = status == ApplicationUserStatus.active;
    return TextButton(
      onPressed: onToggleStatus,
      style: TextButton.styleFrom(foregroundColor: isActive ? theme.colorScheme.error : null),
      child: Text(isActive ? 'Deactivate' : 'Activate'),
    );
  }
}
