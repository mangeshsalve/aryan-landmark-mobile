/// Matches openapi.yaml `components.schemas.Notification` exactly. Named
/// `AppNotification` (not `Notification`) to avoid colliding with
/// Flutter's own `dart:widgets` `Notification` class.
///
/// `type`/`entityType` are plain strings in the contract — not backed by
/// an enum (only an `example` value is documented, e.g. `INQUIRY_ASSIGNED`
/// / `INQUIRY`) — deliberately so a future notification type doesn't need
/// a contract change. Flutter compares them as raw strings rather than
/// inventing a Dart enum the backend doesn't define.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.isRead,
    required this.createdAt,
    this.entityType,
    this.entityId,
    this.readAt,
  });

  final String id;
  final String type;
  final String title;
  final String message;

  /// With `entityType == 'INQUIRY'`, [entityId] is the inquiry to
  /// navigate to (openapi.yaml description).
  final String? entityType;
  final String? entityId;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get referencesInquiry => entityType == 'INQUIRY' && entityId != null;

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      entityType: json['entityType'] as String?,
      entityId: json['entityId'] as String?,
      isRead: json['isRead'] as bool? ?? false,
      readAt: json['readAt'] != null ? DateTime.tryParse(json['readAt'] as String) : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
