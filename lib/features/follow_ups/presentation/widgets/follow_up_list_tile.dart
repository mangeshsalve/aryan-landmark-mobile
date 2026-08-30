import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_format.dart';
import '../../data/models/follow_up.dart';

/// One follow-up row in the Inquiry Detail screen's Follow-ups section
/// (CLAUDE.md Phase 16 Part 3). Tapping the row opens Edit; a PENDING
/// follow-up also gets a quick "Mark Complete" action, since that's the
/// single most common action taken on a follow-up.
class FollowUpListTile extends StatelessWidget {
  const FollowUpListTile({
    super.key,
    required this.followUp,
    required this.onTap,
    required this.onMarkComplete,
    required this.isMarkingComplete,
  });

  final FollowUp followUp;
  final VoidCallback onTap;
  final VoidCallback onMarkComplete;
  final bool isMarkingComplete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCompleted = followUp.isCompleted;
    final notes = followUp.notes;

    return ListTile(
      leading: Icon(isCompleted ? Icons.check_circle_outline : Icons.schedule_outlined),
      title: Text(formatFriendlyDateTime(followUp.scheduledAt)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (notes != null && notes.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(notes),
          ],
          const SizedBox(height: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                followUp.status?.label ?? 'Unknown',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: isCompleted ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (followUp.reminderEnabled) ...[
                const SizedBox(width: 8),
                Icon(Icons.notifications_active_outlined, size: 14, color: theme.colorScheme.onSurfaceVariant),
              ],
            ],
          ),
        ],
      ),
      trailing: isCompleted
          ? null
          : (isMarkingComplete
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5))
              : IconButton(
                  icon: const Icon(Icons.check_circle_outline),
                  tooltip: 'Mark Complete',
                  onPressed: onMarkComplete,
                )),
      onTap: onTap,
    );
  }
}
