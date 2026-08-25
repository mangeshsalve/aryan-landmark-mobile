import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/application/auth_controller.dart';

/// Placeholder dashboard content, rendered inside [AppShell]. Business
/// functionality (KPIs, counts, reports) is out of scope for this phase
/// (CLAUDE.md Phase 3 section 7) — this only proves the authenticated user
/// is available inside the shell.
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Welcome, ${user?.name ?? ''}', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            user?.role?.label ?? 'Unknown role',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
