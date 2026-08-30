import 'property.dart';

/// Matches openapi.yaml `components.schemas.CreatePropertyRequest` — minus
/// `priceUnit`, which the backend still accepts but Flutter deliberately
/// never sends (client requirement: India-only, price is implicitly INR —
/// no price-unit input exists anywhere in the UI). `propertyType` and
/// `category` are the only required fields.
class CreatePropertyRequest {
  const CreatePropertyRequest({
    required this.propertyType,
    required this.category,
    this.propertyCode,
    this.area,
    this.areaUnit,
    this.price,
    this.gatNoDetails,
    this.description,
    this.address,
    this.locality,
    this.city,
    this.state,
    this.pincode,
    this.latitude,
    this.longitude,
    this.mapUrl,
  });

  final String propertyType;
  final PropertyCategory category;
  final String? propertyCode;
  final double? area;
  final String? areaUnit;
  final double? price;
  final String? gatNoDetails;
  final String? description;
  final String? address;
  final String? locality;
  final String? city;
  final String? state;
  final String? pincode;
  final double? latitude;
  final double? longitude;
  final String? mapUrl;

  Map<String, dynamic> toJson() {
    return {
      'propertyType': propertyType,
      'category': category.toApi(),
      if (propertyCode != null && propertyCode!.isNotEmpty) 'propertyCode': propertyCode,
      if (area != null) 'area': area,
      if (areaUnit != null && areaUnit!.isNotEmpty) 'areaUnit': areaUnit,
      if (price != null) 'price': price,
      if (gatNoDetails != null && gatNoDetails!.isNotEmpty) 'gatNoDetails': gatNoDetails,
      if (description != null && description!.isNotEmpty) 'description': description,
      if (address != null && address!.isNotEmpty) 'address': address,
      if (locality != null && locality!.isNotEmpty) 'locality': locality,
      if (city != null && city!.isNotEmpty) 'city': city,
      if (state != null && state!.isNotEmpty) 'state': state,
      if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (mapUrl != null && mapUrl!.isNotEmpty) 'mapUrl': mapUrl,
    };
  }
}
