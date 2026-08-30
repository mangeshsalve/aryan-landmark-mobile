import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/models/pagination.dart';
import 'models/create_property_request.dart';
import 'models/property.dart';
import 'models/update_property_request.dart';

/// Data access for properties. Talks only to [ApiClient] (CLAUDE.md
/// section 7). Backed by openapi.yaml's `Properties` endpoints:
/// `GET /properties` (list), `GET /properties/{propertyId}` (detail),
/// `POST /properties` (create), `PATCH /properties/{propertyId}` (update).
/// All require `applicationBearer` (ADMIN/EMPLOYEE).
class PropertyRepository {
  PropertyRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<({List<Property> properties, Pagination? pagination})> list({
    required int page,
    int pageSize = 20,
    String? search,
    PropertyStatus? status,
    PropertyCategory? category,
    String? city,
  }) async {
    final result = await _apiClient.getList(
      '/properties',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (status != null) 'status': status.toApi(),
        if (category != null) 'category': category.toApi(),
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
      },
    );

    return (
      properties: result.data.map((e) => Property.fromJson(e as Map<String, dynamic>)).toList(),
      pagination: result.pagination != null ? Pagination.fromJson(result.pagination!) : null,
    );
  }

  Future<Property> getById(String id) async {
    final data = await _apiClient.get('/properties/$id');
    return Property.fromJson(data as Map<String, dynamic>);
  }

  Future<Property> create(CreatePropertyRequest request) async {
    final data = await _apiClient.post('/properties', data: request.toJson());
    return Property.fromJson(data as Map<String, dynamic>);
  }

  Future<Property> update(String id, UpdatePropertyRequest request) async {
    final data = await _apiClient.patch('/properties/$id', data: request.toJson());
    return Property.fromJson(data as Map<String, dynamic>);
  }

  /// `DELETE /properties/{propertyId}` — ADMIN only (Phase 18A). Never
  /// blocked by linked inquiries — they simply lose the property link
  /// server-side (ON DELETE SET NULL); Flutter does not touch inquiry
  /// data itself.
  Future<void> delete(String id) async {
    await _apiClient.delete('/properties/$id');
  }
}

final propertyRepositoryProvider = Provider<PropertyRepository>((ref) {
  return PropertyRepository(ref.watch(apiClientProvider));
});
