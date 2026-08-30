import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/notification_repository.dart';
import 'notification_mark_read_state.dart';
import 'notifications_controller.dart';

/// Owns `PATCH /notifications/{id}` (mark read/unread). On success,
/// refreshes the notification list so the unread indicator/badge reflects
/// the change immediately.
class NotificationMarkReadController extends Notifier<NotificationMarkReadState> {
  @override
  NotificationMarkReadState build() => const NotificationMarkReadState();

  Future<bool> setRead(String id, bool isRead) async {
    state = NotificationMarkReadState(status: NotificationMarkReadStatus.submitting, targetId: id);
    try {
      await ref.read(notificationRepositoryProvider).setRead(id, isRead);
      state = const NotificationMarkReadState();
      ref.read(notificationsControllerProvider.notifier).refresh();
      return true;
    } on AppException catch (e) {
      state = NotificationMarkReadState(status: NotificationMarkReadStatus.error, targetId: id, errorMessage: e.message);
      return false;
    } catch (_) {
      state = NotificationMarkReadState(
        status: NotificationMarkReadStatus.error,
        targetId: id,
        errorMessage: const UnknownException().message,
      );
      return false;
    }
  }
}

final notificationMarkReadControllerProvider = NotifierProvider<NotificationMarkReadController, NotificationMarkReadState>(
  NotificationMarkReadController.new,
);
