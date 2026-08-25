import 'package:flutter/material.dart';

import '../../../properties/data/models/property.dart';

/// Deliberately a photo-forward card (not the plain `ListTile` the
/// authenticated Properties screen uses) so the public browsing
/// experience reads as a distinct, customer-facing surface (CLAUDE.md
/// Phase 8 section 8). Not tappable — there is no public property detail
/// endpoint, so this card is the full extent of what can be shown
/// (section 5).
class PublicPropertyCard extends StatelessWidget {
  const PublicPropertyCard({super.key, required this.property});

  final Property property;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final photoUrl = property.photoUrls.isNotEmpty ? property.photoUrls.first : null;

    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: photoUrl != null
                ? Image.network(
                    photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => _PhotoPlaceholder(theme: theme),
                  )
                : _PhotoPlaceholder(theme: theme),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: Text(property.propertyCode, style: theme.textTheme.titleMedium)),
                    if (property.category != null) Chip(label: Text(property.category!.label), visualDensity: VisualDensity.compact),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  [
                    property.propertyType,
                    if (property.city != null && property.city!.isNotEmpty) property.city!,
                  ].join(' • '),
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (property.area != null)
                      Text('${property.area} ${property.areaUnit ?? ''}'.trim(), style: theme.textTheme.bodyMedium),
                    if (property.price != null)
                      Text(
                        '${property.price} ${property.priceUnit ?? ''}'.trim(),
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({required this.theme});

  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Icon(Icons.home_work_outlined, size: 40, color: theme.colorScheme.outline),
    );
  }
}
