import '../data/models/managed_user.dart';

enum MasterUserUpdateStatus { idle, submitting, success, error }

/// Shared by the Edit User form submit and the user list's quick
/// activate/deactivate action — [targetUserId] lets each row-level widget
/// tell whether *it* is the one currently submitting.
class MasterUserUpdateState {
  const MasterUserUpdateState({
    this.status = MasterUserUpdateStatus.idle,
    this.targetUserId,
    this.errorMessage,
    this.updatedUser,
  });

  final MasterUserUpdateStatus status;
  final String? targetUserId;
  final String? errorMessage;
  final ManagedUser? updatedUser;
}
