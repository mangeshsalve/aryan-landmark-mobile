import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/models/pagination.dart';
import 'models/app_notification.dart';

/// Data access for in-app notifications. Talks only to [ApiClient]
/// (CLAUDE.md section 7). Backed by openapi.yaml's `Notifications`
/// endpoints: `GET /notifications` (list, always scoped to the caller —
/// there is no way to list another user's), `PATCH /notifications/{id}`
/// (mark read/unread — the only supported update). No POST: a
/// notification is only ever created server-side as a side effect of an
/// ADMIN assigning/reassigning an inquiry to an employee.
class NotificationRepository {
  NotificationRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<({List<AppNotification> notifications, Pagination? pagination})> list({
    required int page,
    int pageSize = 20,
    bool? isRead,
  }) async {
    final result = await _apiClient.getList(
      '/notifications',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        'isRead': ?isRead,
      },
    );

    return (
      notifications: result.data.map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList(),
      pagination: result.pagination != null ? Pagination.fromJson(result.pagination!) : null,
    );
  }

  Future<AppNotification> setRead(String id, bool isRead) async {
    final data = await _apiClient.patch('/notifications/$id', data: {'isRead': isRead});
    return AppNotification.fromJson(data as Map<String, dynamic>);
  }
}

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(apiClientProvider));
});
