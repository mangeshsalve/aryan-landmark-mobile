import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../attachments/presentation/open_attachment_url.dart';
import '../../data/models/property.dart';
import 'property_form_controllers.dart';

/// The `propertyType`/`category` + optional-detail fields shared by
/// create and edit property forms — the required/optional split matches
/// `CreatePropertyRequest` exactly.
///
/// Price Unit is deliberately not collected here (client requirement:
/// India-only, price is implicitly INR) — `CreatePropertyRequest` no
/// longer sends `priceUnit`, even though the backend still accepts it.
///
/// `areaUnit` is owned by the parent screen's state (mirrors `category`)
/// rather than a `TextEditingController`, since it's now a dropdown of
/// [kPropertyAreaUnits] instead of free text.
class PropertyFormFields extends StatelessWidget {
  const PropertyFormFields({
    super.key,
    required this.controllers,
    required this.category,
    required this.onCategoryChanged,
    required this.areaUnit,
    required this.onAreaUnitChanged,
    required this.enabled,
  });

  final PropertyFormControllers controllers;
  final PropertyCategory? category;
  final ValueChanged<PropertyCategory?> onCategoryChanged;
  final String? areaUnit;
  final ValueChanged<String?> onAreaUnitChanged;
  final bool enabled;

  /// Opens Google Maps externally so the user can search for and pin a
  /// location, using whatever address fields are already filled in as a
  /// starting search query — no API key, no embedded map, no new package
  /// (reuses the same external-launch pattern as
  /// `openAttachmentUrl`/the PDF export's map link). The user is expected
  /// to share/copy the resulting Google Maps link and paste it into the
  /// Map URL field below (see [_pasteMapUrl]) — this is the "smallest
  /// safe" approach possible without a Google Maps API key.
  Future<void> _chooseLocationOnMap(BuildContext context) async {
    final queryParts = [
      controllers.address.text.trim(),
      controllers.locality.text.trim(),
      controllers.city.text.trim(),
      controllers.state.text.trim(),
      controllers.pincode.text.trim(),
    ].where((s) => s.isNotEmpty).toList();

    final url = queryParts.isEmpty
        ? 'https://www.google.com/maps'
        : 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(queryParts.join(', '))}';

    final opened = await openAttachmentUrl(url);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Google Maps. Please make sure it is installed.')),
      );
    }
  }

  Future<void> _pasteMapUrl(BuildContext context) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim();
    if (text == null || text.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Clipboard is empty.')));
      }
      return;
    }
    controllers.mapUrl.text = text;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: 'Property Type',
          controller: controllers.propertyType,
          enabled: enabled,
          textInputAction: TextInputAction.next,
          validator: (value) => Validators.required(value, fieldName: 'Property Type'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<PropertyCategory>(
          initialValue: category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
          items: [for (final c in PropertyCategory.values) DropdownMenuItem(value: c, child: Text(c.label))],
          onChanged: enabled ? onCategoryChanged : null,
          validator: (value) => value == null ? 'Category is required' : null,
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Property Code', controller: controllers.propertyCode, enabled: enabled, textInputAction: TextInputAction.next),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Area',
                controller: controllers.area,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                validator: numericFieldValidator,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: _AreaUnitDropdown(value: areaUnit, onChanged: enabled ? onAreaUnitChanged : null)),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Price (₹)',
          controller: controllers.price,
          enabled: enabled,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          validator: numericFieldValidator,
        ),
        const SizedBox(height: 16),
        AppTextField(label: 'Gat No. Details', controller: controllers.gatNoDetails, enabled: enabled, textInputAction: TextInputAction.next),
        const SizedBox(height: 16),
        AppTextField(label: 'Description', controller: controllers.description, enabled: enabled, textInputAction: TextInputAction.next),
        const SizedBox(height: 16),
        AppTextField(label: 'Address', controller: controllers.address, enabled: enabled, textInputAction: TextInputAction.next),
        const SizedBox(height: 16),
        AppTextField(label: 'Locality', controller: controllers.locality, enabled: enabled, textInputAction: TextInputAction.next),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(label: 'City', controller: controllers.city, enabled: enabled, textInputAction: TextInputAction.next),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(label: 'State', controller: controllers.state, enabled: enabled, textInputAction: TextInputAction.next),
            ),
          ],
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Pincode',
          controller: controllers.pincode,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Latitude',
                controller: controllers.latitude,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textInputAction: TextInputAction.next,
                validator: numericFieldValidator,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(
                label: 'Longitude',
                controller: controllers.longitude,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                textInputAction: TextInputAction.next,
                validator: numericFieldValidator,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: enabled ? () => _chooseLocationOnMap(context) : null,
          icon: const Icon(Icons.location_on_outlined),
          label: const Text('Choose Location on Map'),
        ),
        const SizedBox(height: 4),
        Text(
          'Opens Google Maps to search for and pin the location. Share/copy the resulting link there, '
          'then paste it below — this app has no Google Maps API key, so location can\'t be picked in-app.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Map URL',
          controller: controllers.mapUrl,
          enabled: enabled,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
          validator: mapUrlValidator,
          suffixIcon: IconButton(
            icon: const Icon(Icons.content_paste),
            tooltip: 'Paste from clipboard',
            onPressed: enabled ? () => _pasteMapUrl(context) : null,
          ),
        ),
      ],
    );
  }
}

/// A `DropdownButtonFormField<String?>` over [kPropertyAreaUnits] — plain
/// `String`, not a real enum, since the backend has no `areaUnit` enum to
/// mirror. If [value] is a legacy value not in that list (older data,
/// entered back when this was a free-text field), it's injected as an
/// extra selectable item labeled "(existing value)" rather than being
/// dropped or crashing the dropdown — `DropdownButtonFormField` requires
/// its current value to be among `items`.
class _AreaUnitDropdown extends StatelessWidget {
  const _AreaUnitDropdown({required this.value, required this.onChanged});

  final String? value;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final isLegacyValue = value != null && value!.isNotEmpty && !kPropertyAreaUnits.contains(value);

    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'Area Unit', border: OutlineInputBorder()),
      items: [
        const DropdownMenuItem(value: null, child: Text('Not set')),
        for (final unit in kPropertyAreaUnits) DropdownMenuItem(value: unit, child: Text(unit)),
        if (isLegacyValue) DropdownMenuItem(value: value, child: Text('$value (existing value)')),
      ],
      onChanged: onChanged,
    );
  }
}
