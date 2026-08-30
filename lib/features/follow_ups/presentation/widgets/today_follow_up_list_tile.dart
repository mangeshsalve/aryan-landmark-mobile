import 'package:flutter/material.dart';

import '../../../../core/utils/date_time_format.dart';
import '../../data/models/today_follow_up.dart';

/// One row in the dashboard's Today's Follow-ups section (CLAUDE.md Phase
/// 16 Part 6). `item.inquiry.customer` is null for a lightweight inquiry —
/// falls back to the inquiry number rather than assuming a customer name
/// is always available (Part 11).
class TodayFollowUpListTile extends StatelessWidget {
  const TodayFollowUpListTile({super.key, required this.item, required this.onTap});

  final TodayFollowUp item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final customerName = item.inquiry.customer?.name;
    final isCompleted = item.followUp.isCompleted;

    return ListTile(
      leading: Icon(isCompleted ? Icons.check_circle_outline : Icons.schedule_outlined),
      title: Text(customerName ?? 'Inquiry ${item.inquiry.inquiryNumber}'),
      subtitle: Text('${item.inquiry.inquiryNumber} • ${formatFriendlyTime(item.followUp.scheduledAt)}'),
      trailing: Text(
        item.followUp.status?.label ?? 'Unknown',
        style: theme.textTheme.labelMedium?.copyWith(
          color: isCompleted ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: onTap,
    );
  }
}
