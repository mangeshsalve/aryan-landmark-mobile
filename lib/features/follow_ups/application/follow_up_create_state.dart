import '../data/models/follow_up.dart';

enum FollowUpCreateStatus { idle, submitting, success, error }

class FollowUpCreateState {
  const FollowUpCreateState({this.status = FollowUpCreateStatus.idle, this.errorMessage, this.createdFollowUp});

  final FollowUpCreateStatus status;
  final String? errorMessage;
  final FollowUp? createdFollowUp;
}
