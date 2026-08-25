import 'package:flutter/material.dart';

import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/models/property.dart';
import 'property_form_controllers.dart';

/// The `propertyType`/`category` + optional-detail fields shared by
/// create and edit property forms — the required/optional split matches
/// `CreatePropertyRequest` exactly.
class PropertyFormFields extends StatelessWidget {
  const PropertyFormFields({
    super.key,
    required this.controllers,
    required this.category,
    required this.onCategoryChanged,
    required this.enabled,
  });

  final PropertyFormControllers controllers;
  final PropertyCategory? category;
  final ValueChanged<PropertyCategory?> onCategoryChanged;
  final bool enabled;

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
            Expanded(
              child: AppTextField(label: 'Area Unit', controller: controllers.areaUnit, enabled: enabled, textInputAction: TextInputAction.next),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'Price',
                controller: controllers.price,
                enabled: enabled,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textInputAction: TextInputAction.next,
                validator: numericFieldValidator,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AppTextField(label: 'Price Unit', controller: controllers.priceUnit, enabled: enabled, textInputAction: TextInputAction.next),
            ),
          ],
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
        AppTextField(
          label: 'Map URL',
          controller: controllers.mapUrl,
          enabled: enabled,
          keyboardType: TextInputType.url,
          textInputAction: TextInputAction.done,
        ),
      ],
    );
  }
}
