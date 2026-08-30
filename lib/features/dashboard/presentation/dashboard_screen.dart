import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../auth/application/auth_controller.dart';
import '../../follow_ups/application/today_follow_ups_controller.dart';
import '../../follow_ups/application/today_follow_ups_state.dart';
import '../../follow_ups/presentation/widgets/today_follow_up_list_tile.dart';

/// Dashboard content, rendered inside [AppShell]. Business functionality
/// beyond the welcome header and Today's Follow-ups (CLAUDE.md Phase 16
/// Part 6) is still out of scope (CLAUDE.md Phase 3 section 7).
class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final followUpsState = ref.watch(todayFollowUpsControllerProvider);
    final theme = Theme.of(context);

    return RefreshIndicator(
      onRefresh: () => ref.read(todayFollowUpsControllerProvider.notifier).refresh(),
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text('Welcome, ${user?.name ?? ''}', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(user?.role?.label ?? 'Unknown role', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 32),
          Text("Today's Follow-ups", style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          _buildFollowUps(context, ref, followUpsState),
        ],
      ),
    );
  }

  Widget _buildFollowUps(BuildContext context, WidgetRef ref, TodayFollowUpsState state) {
    final theme = Theme.of(context);
    switch (state.status) {
      case TodayFollowUpsStatus.loading:
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: CircularProgressIndicator()),
        );
      case TodayFollowUpsStatus.error:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.errorMessage ?? 'Could not load today\'s follow-ups.',
                style: TextStyle(color: theme.colorScheme.error),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => ref.read(todayFollowUpsControllerProvider.notifier).refresh(),
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      case TodayFollowUpsStatus.empty:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text('No follow-ups scheduled for today.', style: theme.textTheme.bodyMedium),
        );
      case TodayFollowUpsStatus.data:
        return Column(
          children: [
            for (final item in state.followUps)
              TodayFollowUpListTile(
                item: item,
                onTap: () => context.push(RoutePaths.inquiryDetail(item.inquiry.id)),
              ),
          ],
        );
    }
  }
}
