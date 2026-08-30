import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/route_paths.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_view.dart';
import '../application/notification_mark_read_controller.dart';
import '../application/notifications_controller.dart';
import '../application/notifications_state.dart';
import '../data/models/app_notification.dart';
import 'widgets/notification_list_tile.dart';

/// The caller's own in-app notifications (`GET /notifications`), pushed on
/// top of the shell — reached via the bell icon in `AppShell`'s AppBar,
/// mirroring how `/profile` is reached (CLAUDE.md Phase 20).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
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
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(notificationsControllerProvider.notifier).loadMore();
    }
  }

  Future<void> _handleTap(AppNotification notification) async {
    if (!notification.isRead) {
      // Fire-and-forget-ish — navigation shouldn't wait on this, and a
      // failure here is non-critical (the notification just stays
      // unread; nothing else depends on it).
      unawaited(ref.read(notificationMarkReadControllerProvider.notifier).setRead(notification.id, true));
    }
    if (notification.referencesInquiry) {
      context.push(RoutePaths.inquiryDetail(notification.entityId!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(notificationsControllerProvider);
    final controller = ref.read(notificationsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: SafeArea(child: _buildBody(context, state, controller)),
    );
  }

  Widget _buildBody(BuildContext context, NotificationsState state, NotificationsController controller) {
    switch (state.status) {
      case NotificationsStatus.loading:
        return const LoadingView();
      case NotificationsStatus.error:
        return ErrorView(message: state.errorMessage ?? 'Something went wrong.', onRetry: controller.refresh);
      case NotificationsStatus.empty:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView(
            children: [
              SizedBox(
                height: MediaQuery.sizeOf(context).height * 0.6,
                child: const EmptyView(message: 'No notifications yet.', icon: Icons.notifications_none_outlined),
              ),
            ],
          ),
        );
      case NotificationsStatus.data:
        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.separated(
            controller: _scrollController,
            itemCount: state.notifications.length + (state.hasMore ? 1 : 0),
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index >= state.notifications.length) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              final notification = state.notifications[index];
              return NotificationListTile(notification: notification, onTap: () => _handleTap(notification));
            },
          ),
        );
    }
  }
}
