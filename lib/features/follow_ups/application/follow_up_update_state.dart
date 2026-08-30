import '../data/models/follow_up.dart';

enum FollowUpUpdateStatus { idle, submitting, success, error }

/// Shared by the Edit Follow-up form submit and the inquiry detail
/// screen's quick "Mark Complete" action — [targetFollowUpId] lets each
/// row-level widget tell whether *it* is the one currently submitting.
class FollowUpUpdateState {
  const FollowUpUpdateState({
    this.status = FollowUpUpdateStatus.idle,
    this.targetFollowUpId,
    this.errorMessage,
    this.updatedFollowUp,
  });

  final FollowUpUpdateStatus status;
  final String? targetFollowUpId;
  final String? errorMessage;
  final FollowUp? updatedFollowUp;
}
