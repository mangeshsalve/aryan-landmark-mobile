import 'package:flutter/material.dart';

import '../../data/models/inquiry.dart';

/// Customer name is the primary header (Phase 20B) — `customerName` is
/// present on list items now (unlike the full `customer` object, which
/// stays detail-only), so this needs no extra API call. Falls back to the
/// inquiry number when null/empty (a lightweight inquiry with no linked
/// customer yet), matching the existing fallback style used elsewhere in
/// this app rather than ever showing "null" or a raw id.
class InquiryListTile extends StatelessWidget {
  const InquiryListTile({super.key, required this.inquiry, required this.onTap});

  final Inquiry inquiry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final customerName = inquiry.customerName;
    final hasCustomerName = customerName != null && customerName.trim().isNotEmpty;

    final subtitleParts = <String>[
      // Only listed separately when it isn't already the title.
      if (hasCustomerName) inquiry.inquiryNumber,
      if (inquiry.type != null) inquiry.type!.label,
      if (inquiry.property != null) inquiry.property!.propertyCode,
    ];

    return ListTile(
      leading: CircleAvatar(child: Icon(inquiry.isSubmitted ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined)),
      title: Text(hasCustomerName ? customerName : inquiry.inquiryNumber),
      subtitle: Text(subtitleParts.isEmpty ? 'No property type set' : subtitleParts.join(' • ')),
      trailing: Wrap(
        spacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (inquiry.priority != null) Chip(label: Text(inquiry.priority!.label), visualDensity: VisualDensity.compact),
          if (inquiry.status != null) Chip(label: Text(inquiry.status!.label), visualDensity: VisualDensity.compact),
        ],
      ),
      onTap: onTap,
    );
  }
}
