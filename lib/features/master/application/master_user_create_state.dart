import '../data/models/managed_user.dart';

enum MasterUserCreateStatus { idle, submitting, success, error }

class MasterUserCreateState {
  const MasterUserCreateState({this.status = MasterUserCreateStatus.idle, this.errorMessage, this.createdUser});

  final MasterUserCreateStatus status;
  final String? errorMessage;
  final ManagedUser? createdUser;
}
