import 'package:flutter/material.dart';

import '../../data/models/create_property_request.dart';
import '../../data/models/property.dart';

/// Bundles the `TextEditingController`s shared by the create and edit
/// property forms, plus conversion to/from [Property]/[CreatePropertyRequest],
/// so those ~16 fields aren't duplicated across two screens.
///
/// `areaUnit` is deliberately NOT a `TextEditingController` here — it's a
/// dropdown-selected value now, owned by the same screen-level state that
/// already owns `category` (mirrors that exact pattern), and passed into
/// [toCreateRequest] directly.
class PropertyFormControllers {
  PropertyFormControllers()
      : propertyCode = TextEditingController(),
        propertyType = TextEditingController(),
        area = TextEditingController(),
        price = TextEditingController(),
        gatNoDetails = TextEditingController(),
        description = TextEditingController(),
        address = TextEditingController(),
        locality = TextEditingController(),
        city = TextEditingController(),
        state = TextEditingController(),
        pincode = TextEditingController(),
        latitude = TextEditingController(),
        longitude = TextEditingController(),
        mapUrl = TextEditingController();

  final TextEditingController propertyCode;
  final TextEditingController propertyType;
  final TextEditingController area;
  final TextEditingController price;
  final TextEditingController gatNoDetails;
  final TextEditingController description;
  final TextEditingController address;
  final TextEditingController locality;
  final TextEditingController city;
  final TextEditingController state;
  final TextEditingController pincode;
  final TextEditingController latitude;
  final TextEditingController longitude;
  final TextEditingController mapUrl;

  void fillFrom(Property property) {
    propertyCode.text = property.propertyCode;
    propertyType.text = property.propertyType;
    area.text = property.area?.toString() ?? '';
    price.text = property.price?.toString() ?? '';
    gatNoDetails.text = property.gatNoDetails ?? '';
    description.text = property.description ?? '';
    address.text = property.address ?? '';
    locality.text = property.locality ?? '';
    city.text = property.city ?? '';
    state.text = property.state ?? '';
    pincode.text = property.pincode ?? '';
    latitude.text = property.latitude?.toString() ?? '';
    longitude.text = property.longitude?.toString() ?? '';
    mapUrl.text = property.mapUrl ?? '';
  }

  CreatePropertyRequest toCreateRequest(PropertyCategory category, {String? areaUnit}) {
    return CreatePropertyRequest(
      propertyType: propertyType.text.trim(),
      category: category,
      propertyCode: _orNull(propertyCode),
      area: _numOrNull(area),
      areaUnit: areaUnit,
      price: _numOrNull(price),
      gatNoDetails: _orNull(gatNoDetails),
      description: _orNull(description),
      address: _orNull(address),
      locality: _orNull(locality),
      city: _orNull(city),
      state: _orNull(state),
      pincode: _orNull(pincode),
      latitude: _numOrNull(latitude),
      longitude: _numOrNull(longitude),
      mapUrl: _orNull(mapUrl),
    );
  }

  void dispose() {
    propertyCode.dispose();
    propertyType.dispose();
    area.dispose();
    price.dispose();
    gatNoDetails.dispose();
    description.dispose();
    address.dispose();
    locality.dispose();
    city.dispose();
    state.dispose();
    pincode.dispose();
    latitude.dispose();
    longitude.dispose();
    mapUrl.dispose();
  }

  static String? _orNull(TextEditingController c) => c.text.trim().isEmpty ? null : c.text.trim();

  static double? _numOrNull(TextEditingController c) => c.text.trim().isEmpty ? null : double.tryParse(c.text.trim());
}

String? numericFieldValidator(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  return double.tryParse(value.trim()) == null ? 'Enter a valid number' : null;
}

/// Lightweight, offline sanity check for the pasted "Map URL" field
/// (CLAUDE.md Phase 24A). This only catches an obviously-wrong paste — a
/// random link, plain text, an unrelated site — never a network call, and
/// it proves nothing about whether the location itself is correct.
/// `mapUrl` is optional, so empty is always allowed.
String? mapUrlValidator(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final text = value.trim();
  final withScheme = text.contains('://') ? text : 'https://$text';
  final uri = Uri.tryParse(withScheme);
  if (uri == null || uri.host.isEmpty) {
    return 'Enter a valid Google Maps link';
  }
  final host = uri.host.toLowerCase();
  final path = uri.path.toLowerCase();
  final isShortLink = host == 'goo.gl' || host == 'maps.app.goo.gl' || host == 'g.co';
  final isMapsHost = host == 'maps.google.com' || (host.contains('google.') && path.startsWith('/maps'));
  if (!isShortLink && !isMapsHost) {
    return 'This doesn\'t look like a Google Maps link';
  }
  return null;
}
