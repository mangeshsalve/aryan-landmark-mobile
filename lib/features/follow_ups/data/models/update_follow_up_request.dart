import 'follow_up.dart';

/// Matches openapi.yaml `components.schemas.UpdateFollowUpRequest` exactly
/// — everything from `CreateFollowUpRequest`, all optional. Setting
/// `status: COMPLETED` is how a follow-up is completed — there is no
/// separate "complete" endpoint (CLAUDE.md Phase 16 Part 5). `notes` is
/// sent whenever non-null (including empty), since the Edit Follow-up
/// form always submits the current text — unlike other optional-field
/// edit forms in this app, clearing notes here is a meaningful, supported
/// action, not an accidental omission.
class UpdateFollowUpRequest {
  const UpdateFollowUpRequest({
    this.scheduledAt,
    this.status,
    this.notes,
    this.reminderEnabled,
  });

  final DateTime? scheduledAt;
  final FollowUpStatus? status;
  final String? notes;
  final bool? reminderEnabled;

  Map<String, dynamic> toJson() {
    return {
      if (scheduledAt != null) 'scheduledAt': scheduledAt!.toUtc().toIso8601String(),
      if (status != null) 'status': status!.toApi(),
      if (notes != null) 'notes': notes,
      if (reminderEnabled != null) 'reminderEnabled': reminderEnabled,
    };
  }
}
