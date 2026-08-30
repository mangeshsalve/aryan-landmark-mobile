import '../data/models/app_notification.dart';

enum NotificationsStatus { loading, data, empty, error }

class NotificationsState {
  const NotificationsState({
    this.status = NotificationsStatus.loading,
    this.notifications = const [],
    this.page = 1,
    this.hasMore = false,
    this.isLoadingMore = false,
    this.errorMessage,
  });

  final NotificationsStatus status;
  final List<AppNotification> notifications;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final String? errorMessage;
}
