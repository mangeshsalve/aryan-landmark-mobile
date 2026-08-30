enum NotificationMarkReadStatus { idle, submitting, error }

/// [targetId] lets a specific row know whether *it* is the one currently
/// submitting, mirroring `MasterUserUpdateState`'s established pattern.
class NotificationMarkReadState {
  const NotificationMarkReadState({
    this.status = NotificationMarkReadStatus.idle,
    this.targetId,
    this.errorMessage,
  });

  final NotificationMarkReadStatus status;
  final String? targetId;
  final String? errorMessage;
}
