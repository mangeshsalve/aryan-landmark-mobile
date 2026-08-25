import 'package:flutter/material.dart';

import '../../data/models/inquiry.dart';

class InquiryListTile extends StatelessWidget {
  const InquiryListTile({super.key, required this.inquiry, required this.onTap});

  final Inquiry inquiry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      if (inquiry.type != null) inquiry.type!.label,
      if (inquiry.property != null) inquiry.property!.propertyCode,
    ];

    return ListTile(
      leading: CircleAvatar(child: Icon(inquiry.isSubmitted ? Icons.mark_email_read_outlined : Icons.mark_email_unread_outlined)),
      title: Text(inquiry.inquiryNumber),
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
