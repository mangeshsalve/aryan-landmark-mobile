import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/models/pagination.dart';
import 'models/create_customer_request.dart';
import 'models/customer.dart';

/// Data access for master customer records. Talks only to [ApiClient]
/// (CLAUDE.md section 7).
///
/// Backed by openapi.yaml's `Customers` endpoints: `GET /customers` (list),
/// `GET /customers/{id}` (detail), `POST /customers` (create — ADMIN/EMPLOYEE,
/// `applicationBearer`). Customer creation via `/master/customers` (master
/// auth) is intentionally not used here — out of scope per CLAUDE.md section 3.
class CustomerRepository {
  CustomerRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<({List<Customer> customers, Pagination? pagination})> list({
    required int page,
    int pageSize = 20,
    String? search,
  }) async {
    final result = await _apiClient.getList(
      '/customers',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    return (
      customers: result.data.map((e) => Customer.fromJson(e as Map<String, dynamic>)).toList(),
      pagination: result.pagination != null ? Pagination.fromJson(result.pagination!) : null,
    );
  }

  Future<Customer> getById(String id) async {
    final data = await _apiClient.get('/customers/$id');
    return Customer.fromJson(data as Map<String, dynamic>);
  }

  Future<Customer> create(CreateCustomerRequest request) async {
    final data = await _apiClient.post('/customers', data: request.toJson());
    return Customer.fromJson(data as Map<String, dynamic>);
  }

  /// `DELETE /customers/{id}` — ADMIN only (Phase 18A). Rejected with 409
  /// if any inquiry still references this customer.
  Future<void> delete(String id) async {
    await _apiClient.delete('/customers/$id');
  }
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return CustomerRepository(ref.watch(apiClientProvider));
});
