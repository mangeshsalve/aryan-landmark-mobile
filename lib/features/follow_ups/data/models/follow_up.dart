/// Matches openapi.yaml `components.schemas.FollowUpStatus` exactly.
/// Deliberately just these two — no CANCELLED/MISSED/RESCHEDULED/OVERDUE
/// (see the schema's own description).
enum FollowUpStatus {
  pending,
  completed;

  static FollowUpStatus? fromApi(String? value) => switch (value) {
        'PENDING' => FollowUpStatus.pending,
        'COMPLETED' => FollowUpStatus.completed,
        _ => null,
      };

  String toApi() => switch (this) {
        FollowUpStatus.pending => 'PENDING',
        FollowUpStatus.completed => 'COMPLETED',
      };

  String get label => switch (this) {
        FollowUpStatus.pending => 'Pending',
        FollowUpStatus.completed => 'Completed',
      };
}

/// Matches openapi.yaml `components.schemas.FollowUp` exactly (Phase 16A).
class FollowUp {
  const FollowUp({
    required this.id,
    required this.inquiryId,
    required this.scheduledAt,
    required this.reminderEnabled,
    this.status,
    this.notes,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String inquiryId;
  final DateTime scheduledAt;
  final FollowUpStatus? status;
  final String? notes;

  /// Persisted as business data only — no push/email/SMS/local
  /// notification is ever sent when this is true (CLAUDE.md Phase 16
  /// Part 4). Flutter only reads it to show a reminder indicator.
  final bool reminderEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isCompleted => status == FollowUpStatus.completed;

  factory FollowUp.fromJson(Map<String, dynamic> json) {
    return FollowUp(
      id: json['id'] as String,
      inquiryId: json['inquiryId'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      status: FollowUpStatus.fromApi(json['status'] as String?),
      notes: json['notes'] as String?,
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'] as String) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'] as String) : null,
    );
  }
}
