import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_format.dart';
import '../../data/models/app_notification.dart';

/// Unread notifications are bolded with a small dot indicator — read ones
/// render as plain list rows. Tapping any row is handled by the caller
/// (mark-read + optional navigation, per CLAUDE.md Phase 20 Part 4/1).
class NotificationListTile extends StatelessWidget {
  const NotificationListTile({super.key, required this.notification, required this.onTap});

  final AppNotification notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUnread = !notification.isRead;

    return ListTile(
      leading: isUnread
          ? Icon(Icons.circle, size: 10, color: theme.colorScheme.primary)
          : const SizedBox(width: 10),
      title: Text(
        notification.title,
        style: theme.textTheme.titleMedium?.copyWith(fontWeight: isUnread ? FontWeight.bold : FontWeight.normal),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 2),
          Text(notification.message),
          const SizedBox(height: 2),
          Text(
            formatFriendlyDateTime(notification.createdAt),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
      trailing: notification.referencesInquiry ? const Icon(Icons.chevron_right) : null,
      onTap: onTap,
    );
  }
}
