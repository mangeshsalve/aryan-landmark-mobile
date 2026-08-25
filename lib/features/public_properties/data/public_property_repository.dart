import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/models/pagination.dart';
import '../../properties/data/models/property.dart';

/// Data access for public property browsing. Talks only to [ApiClient]
/// (CLAUDE.md section 7), calling the unauthenticated
/// `GET /public/properties` (openapi.yaml — `PublicPropertyListResponse`).
///
/// Reuses the existing [Property] model rather than a duplicate
/// `PublicProperty` type: `PublicProperty` is `allOf: [Property,
/// {photos: PublicPhoto[]}]`, and `Property.fromJson` already handles the
/// `photos` shape (see property.dart).
///
/// Deliberately a separate repository from `PropertyRepository` — this
/// endpoint has no `status`/`search` params, is unauthenticated, and the
/// backend enforces `isPublic=true AND status=AVAILABLE` server-side;
/// Flutter does not reproduce that filter (CLAUDE.md Phase 8 section 6).
class PublicPropertyRepository {
  PublicPropertyRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<({List<Property> properties, Pagination? pagination})> list({
    required int page,
    int pageSize = 20,
    PropertyCategory? category,
    String? city,
  }) async {
    final result = await _apiClient.getList(
      '/public/properties',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (category != null) 'category': category.toApi(),
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      },
    );

    return (
      properties: result.data.map((e) => Property.fromJson(e as Map<String, dynamic>)).toList(),
      pagination: result.pagination != null ? Pagination.fromJson(result.pagination!) : null,
    );
  }
}

final publicPropertyRepositoryProvider = Provider<PublicPropertyRepository>((ref) {
  return PublicPropertyRepository(ref.watch(apiClientProvider));
});
