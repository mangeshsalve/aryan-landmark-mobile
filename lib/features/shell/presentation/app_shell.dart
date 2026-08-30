import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../auth/application/auth_controller.dart';
import '../../auth/data/models/app_user.dart';
import '../../notifications/application/notifications_controller.dart';

/// Reusable authenticated application shell: branding, primary navigation,
/// a user/logout menu, and the current destination's content.
///
/// ADMIN and EMPLOYEE currently share the same operational navigation —
/// nothing in the backend contract or business requirements distinguishes
/// them yet, so no role-based filtering is applied here (CLAUDE.md Phase 3
/// section 5). Role is used only for the account-menu label, never to
/// grant or hide functionality — the backend remains the authorization
/// authority (CLAUDE.md section 12).
class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _destinations = [
    _ShellDestination(icon: Icons.dashboard_outlined, selectedIcon: Icons.dashboard, label: 'Dashboard'),
    _ShellDestination(icon: Icons.people_outline, selectedIcon: Icons.people, label: 'Customers'),
    _ShellDestination(icon: Icons.home_work_outlined, selectedIcon: Icons.home_work, label: 'Properties'),
    _ShellDestination(icon: Icons.forum_outlined, selectedIcon: Icons.forum, label: 'Inquiries'),
  ];

  // Simplest responsive rule that fits this app: a side rail once there's
  // room for one, a bottom bar otherwise. Not a general-purpose breakpoint
  // framework — just enough for phone/tablet/dev-window sizes.
  static const _wideBreakpoint = 700.0;

  void _onDestinationSelected(int index) {
    navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;

    if (isWide) {
      return Scaffold(
        appBar: _ShellAppBar(user: user),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _onDestinationSelected,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in _destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: navigationShell),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: _ShellAppBar(user: user),
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: [
          for (final d in _destinations)
            NavigationDestination(icon: Icon(d.icon), selectedIcon: Icon(d.selectedIcon), label: d.label),
        ],
      ),
    );
  }
}

class _ShellDestination {
  const _ShellDestination({required this.icon, required this.selectedIcon, required this.label});

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

enum _UserMenuAction { profile, logout }

class _ShellAppBar extends ConsumerWidget implements PreferredSizeWidget {
  const _ShellAppBar({required this.user});

  final AppUser? user;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    // Unread count reflects only the currently-loaded page (no dedicated
    // count endpoint exists) — an honest approximation, not exact for a
    // user with more unread notifications than one page holds.
    final unreadCount = ref.watch(notificationsControllerProvider).notifications.where((n) => !n.isRead).length;

    return AppBar(
      title: const Text('Aryan Landmark'),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          icon: Badge(
            label: Text('$unreadCount'),
            isLabelVisible: unreadCount > 0,
            child: const Icon(Icons.notifications_outlined),
          ),
          onPressed: () => context.push(RoutePaths.notifications),
        ),
        PopupMenuButton<_UserMenuAction>(
          tooltip: 'Account',
          icon: CircleAvatar(radius: 16, child: Text(_initials(user?.name))),
          itemBuilder: (context) => [
            PopupMenuItem<_UserMenuAction>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(user?.name ?? '', style: theme.textTheme.titleSmall),
                  Text(
                    user?.role?.label ?? 'Unknown role',
                    style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem(
              value: _UserMenuAction.profile,
              child: Row(children: [Icon(Icons.person_outline), SizedBox(width: 12), Text('Profile')]),
            ),
            const PopupMenuItem(
              value: _UserMenuAction.logout,
              child: Row(children: [Icon(Icons.logout), SizedBox(width: 12), Text('Sign Out')]),
            ),
          ],
          onSelected: (action) {
            switch (action) {
              case _UserMenuAction.profile:
                context.push(RoutePaths.profile);
              case _UserMenuAction.logout:
                ref.read(authControllerProvider.notifier).logout();
            }
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  static String _initials(String? name) {
    if (name == null || name.trim().isEmpty) return '?';
    final parts = name.trim().split(RegExp(r'\s+'));
    final first = parts.first[0];
    final last = parts.length > 1 ? parts.last[0] : '';
    return (first + last).toUpperCase();
  }
}
