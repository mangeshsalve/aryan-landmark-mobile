import '../../../attachments/data/models/attachment.dart';

/// `areaUnit` is `type: string` in openapi.yaml — the backend defines no
/// enum, so this list is a Flutter-only UX choice (client-confirmed:
/// common Indian real-estate units), not a contract constraint. A
/// property's `areaUnit` may still legitimately hold a value outside this
/// list (older data) — see `PropertyFormFields`, which displays such a
/// legacy value safely instead of discarding or crashing on it.
const List<String> kPropertyAreaUnits = ['Sq Ft', 'Sq Yd', 'Sq M', 'Acre', 'Guntha', 'Hectare'];

/// Matches openapi.yaml `components.schemas.PropertyCategory` exactly.
enum PropertyCategory {
  residential,
  industrial,
  commercial,
  agricultural;

  static PropertyCategory? fromApi(String? value) => switch (value) {
        'RESIDENTIAL' => PropertyCategory.residential,
        'INDUSTRIAL' => PropertyCategory.industrial,
        'COMMERCIAL' => PropertyCategory.commercial,
        'AGRICULTURAL' => PropertyCategory.agricultural,
        _ => null,
      };

  String toApi() => switch (this) {
        PropertyCategory.residential => 'RESIDENTIAL',
        PropertyCategory.industrial => 'INDUSTRIAL',
        PropertyCategory.commercial => 'COMMERCIAL',
        PropertyCategory.agricultural => 'AGRICULTURAL',
      };

  String get label => switch (this) {
        PropertyCategory.residential => 'Residential',
        PropertyCategory.industrial => 'Industrial',
        PropertyCategory.commercial => 'Commercial',
        PropertyCategory.agricultural => 'Agricultural',
      };
}

/// Matches openapi.yaml `components.schemas.PropertyStatus` exactly.
enum PropertyStatus {
  available,
  sold,
  onHold,
  inactive;

  static PropertyStatus? fromApi(String? value) => switch (value) {
        'AVAILABLE' => PropertyStatus.available,
        'SOLD' => PropertyStatus.sold,
        'ON_HOLD' => PropertyStatus.onHold,
        'INACTIVE' => PropertyStatus.inactive,
        _ => null,
      };

  String toApi() => switch (this) {
        PropertyStatus.available => 'AVAILABLE',
        PropertyStatus.sold => 'SOLD',
        PropertyStatus.onHold => 'ON_HOLD',
        PropertyStatus.inactive => 'INACTIVE',
      };

  String get label => switch (this) {
        PropertyStatus.available => 'Available',
        PropertyStatus.sold => 'Sold',
        PropertyStatus.onHold => 'On Hold',
        PropertyStatus.inactive => 'Inactive',
      };
}

/// Matches openapi.yaml `components.schemas.Property` exactly. Also used
/// for `PublicProperty` (Phase 8) — that schema is `allOf: [Property,
/// {photos: PublicPhoto[]}]`, i.e. exactly this schema plus a
/// differently-shaped photo array, so no separate public model is needed.
///
/// `photoUrls` is derived from whichever photo array is present:
/// `attachments` (`PropertyDetailResponse`, `attachmentType: PHOTO` items)
/// or `photos` (`PublicProperty`'s narrower `PublicPhoto` shape — no
/// `attachmentType` field, every item is implicitly a photo). Exactly one
/// of the two keys is ever present on a given response; primary photo
/// first either way. Read-only display of already-uploaded photos — no
/// attachment model/service is introduced (upload belongs to a later
/// phase — CLAUDE.md Phase 5 section 14).
class Property {
  const Property({
    required this.id,
    required this.propertyCode,
    required this.propertyType,
    required this.category,
    required this.status,
    required this.isPublic,
    this.area,
    this.areaUnit,
    this.price,
    this.priceUnit,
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
    this.photoUrls = const [],
    this.documents = const [],
  });

  final String id;
  final String propertyCode;
  final String propertyType;
  final PropertyCategory? category;
  final PropertyStatus? status;
  final bool isPublic;
  final double? area;
  final String? areaUnit;
  final double? price;
  final String? priceUnit;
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
  final List<String> photoUrls;

  /// Only ever populated from `PropertyDetailResponse.data.attachments`
  /// (`attachmentType: DOCUMENT`) — the public property response has no
  /// document data at all (Phase 10 Part J), so this is always empty for
  /// a `PublicProperty`.
  final List<Attachment> documents;

  factory Property.fromJson(Map<String, dynamic> json) {
    return Property(
      id: json['id'] as String,
      propertyCode: json['propertyCode'] as String,
      propertyType: json['propertyType'] as String,
      category: PropertyCategory.fromApi(json['category'] as String?),
      status: PropertyStatus.fromApi(json['status'] as String?),
      isPublic: json['isPublic'] as bool? ?? false,
      area: (json['area'] as num?)?.toDouble(),
      areaUnit: json['areaUnit'] as String?,
      price: (json['price'] as num?)?.toDouble(),
      priceUnit: json['priceUnit'] as String?,
      gatNoDetails: json['gatNoDetails'] as String?,
      description: json['description'] as String?,
      address: json['address'] as String?,
      locality: json['locality'] as String?,
      city: json['city'] as String?,
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      mapUrl: json['mapUrl'] as String?,
      photoUrls: _photoUrlsFrom(json),
      documents: _documentsFrom(json),
    );
  }

  static List<Attachment> _documentsFrom(Map<String, dynamic> json) {
    final attachments = json['attachments'];
    if (attachments is! List) return const [];
    return attachments
        .whereType<Map<String, dynamic>>()
        .where((a) => a['attachmentType'] == 'DOCUMENT')
        .map(Attachment.fromJson)
        .toList();
  }

  static List<String> _photoUrlsFrom(Map<String, dynamic> json) {
    final attachments = json['attachments'];
    if (attachments is List) {
      final photos = attachments
          .whereType<Map<String, dynamic>>()
          .where((a) => a['attachmentType'] == 'PHOTO' && a['fileUrl'] != null)
          .toList()
        ..sort((a, b) => (b['isPrimary'] == true ? 1 : 0) - (a['isPrimary'] == true ? 1 : 0));
      return photos.map((a) => a['fileUrl'] as String).toList();
    }
    final publicPhotos = json['photos'];
    if (publicPhotos is List) {
      final photos = publicPhotos.whereType<Map<String, dynamic>>().where((a) => a['fileUrl'] != null).toList()
        ..sort((a, b) => (b['isPrimary'] == true ? 1 : 0) - (a['isPrimary'] == true ? 1 : 0));
      return photos.map((a) => a['fileUrl'] as String).toList();
    }
    return const [];
  }
}
