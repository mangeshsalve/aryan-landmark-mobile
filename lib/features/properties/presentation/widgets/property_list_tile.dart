import 'package:flutter/material.dart';

import '../../data/models/property.dart';

class PropertyListTile extends StatelessWidget {
  const PropertyListTile({super.key, required this.property, required this.onTap});

  final Property property;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final subtitleParts = <String>[
      property.propertyType,
      if (property.city != null && property.city!.isNotEmpty) property.city!,
      if (property.area != null) '${property.area!.toStringAsFixed(0)} ${property.areaUnit ?? ''}'.trim(),
    ];

    return ListTile(
      leading: CircleAvatar(child: Icon(_categoryIcon(property.category))),
      title: Text(property.propertyCode),
      subtitle: Text(subtitleParts.join(' • ')),
      trailing: property.status != null
          ? Chip(label: Text(property.status!.label), visualDensity: VisualDensity.compact)
          : null,
      onTap: onTap,
    );
  }

  IconData _categoryIcon(PropertyCategory? category) => switch (category) {
        PropertyCategory.residential => Icons.home_outlined,
        PropertyCategory.commercial => Icons.store_outlined,
        PropertyCategory.industrial => Icons.factory_outlined,
        PropertyCategory.agricultural => Icons.agriculture_outlined,
        null => Icons.home_work_outlined,
      };
}
