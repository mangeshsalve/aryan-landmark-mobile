import 'follow_up.dart';

/// Matches openapi.yaml `components.schemas.CreateFollowUpRequest` exactly.
/// No `inquiryId` — that comes from the URL path. `scheduledAt` is a
/// single ISO-8601 date-time; the Add Follow-up form combines separate
/// Date/Time fields into this before sending (CLAUDE.md Phase 16 Part 4).
/// `status` is left unset here — the backend defaults a new follow-up to
/// PENDING, and the Add Follow-up screen never shows a status field.
class CreateFollowUpRequest {
  const CreateFollowUpRequest({
    required this.scheduledAt,
    this.status,
    this.notes,
    this.reminderEnabled,
  });

  final DateTime scheduledAt;
  final FollowUpStatus? status;
  final String? notes;
  final bool? reminderEnabled;

  Map<String, dynamic> toJson() {
    return {
      'scheduledAt': scheduledAt.toUtc().toIso8601String(),
      if (status != null) 'status': status!.toApi(),
      if (notes != null && notes!.isNotEmpty) 'notes': notes,
      if (reminderEnabled != null) 'reminderEnabled': reminderEnabled,
    };
  }
}
