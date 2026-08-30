import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/models/app_notification.dart';
import '../data/notification_repository.dart';
import 'notifications_state.dart';

/// Owns the caller's own notification list state: pagination via
/// documented `page`/`pageSize`, and load/error/empty handling — mirrors
/// `CustomersController`'s established pattern. Fetches once on first
/// access (no polling — nothing in this app's existing architecture
/// polls); refreshed explicitly after a mark-read mutation or a manual
/// pull-to-refresh.
class NotificationsController extends Notifier<NotificationsState> {
  static const _pageSize = 20;

  @override
  NotificationsState build() {
    Future.microtask(() => _fetch(page: 1));
    return const NotificationsState();
  }

  Future<void> refresh() => _fetch(page: 1);

  Future<void> loadMore() async {
    final current = state;
    if (current.status != NotificationsStatus.data || !current.hasMore || current.isLoadingMore) return;
    state = NotificationsState(
      status: current.status,
      notifications: current.notifications,
      page: current.page,
      hasMore: current.hasMore,
      isLoadingMore: true,
    );
    await _fetch(page: current.page + 1, append: true);
  }

  Future<void> _fetch({required int page, bool append = false}) async {
    if (!append) {
      state = const NotificationsState(status: NotificationsStatus.loading);
    }

    try {
      final repository = ref.read(notificationRepositoryProvider);
      final result = await repository.list(page: page, pageSize: _pageSize);
      final List<AppNotification> combined = append ? [...state.notifications, ...result.notifications] : result.notifications;

      state = NotificationsState(
        status: combined.isEmpty ? NotificationsStatus.empty : NotificationsStatus.data,
        notifications: combined,
        page: page,
        hasMore: result.pagination?.hasNextPage ?? false,
      );
    } on AppException catch (e) {
      if (append) {
        state = NotificationsState(
          status: state.status,
          notifications: state.notifications,
          page: state.page,
          hasMore: state.hasMore,
        );
      } else {
        state = NotificationsState(status: NotificationsStatus.error, errorMessage: e.message);
      }
    } catch (_) {
      if (!append) {
        state = NotificationsState(status: NotificationsStatus.error, errorMessage: const UnknownException().message);
      }
    }
  }
}

final notificationsControllerProvider = NotifierProvider<NotificationsController, NotificationsState>(
  NotificationsController.new,
);
