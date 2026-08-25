import 'package:flutter/material.dart';

import '../../data/models/customer.dart';

class CustomerListTile extends StatelessWidget {
  const CustomerListTile({super.key, required this.customer, required this.onTap});

  final Customer customer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final initial = customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?';
    return ListTile(
      leading: CircleAvatar(child: Text(initial)),
      title: Text(customer.name),
      subtitle: Text(customer.mobile ?? customer.email ?? 'No contact info'),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
