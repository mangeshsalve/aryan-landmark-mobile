import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/models/pagination.dart';
import '../../auth/data/models/app_user.dart';
import 'models/create_application_user_request.dart';
import 'models/managed_user.dart';
import 'models/update_application_user_request.dart';

/// Data access for MASTER's ADMIN/EMPLOYEE user management. Talks only to
/// [ApiClient] (CLAUDE.md section 7). Backed by openapi.yaml's
/// `Master Management` endpoints: `GET /master/users` (list),
/// `POST /master/users` (create), `PATCH /master/users/{id}` (update) — all
/// `masterBearer`. Deliberately separate from `ApplicationUserRepository`
/// (`GET /users`), which powers the unrelated inquiry-assignment picker
/// under `applicationBearer` and must not be touched (CLAUDE.md Phase 15B
/// Part 13).
class MasterUserRepository {
  MasterUserRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<({List<ManagedUser> users, Pagination? pagination})> list({
    required int page,
    int pageSize = 20,
    String? search,
    AppUserRole? role,
    ApplicationUserStatus? status,
  }) async {
    final result = await _apiClient.getList(
      '/master/users',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (role != null) 'role': role.toApi(),
        if (status != null) 'status': status.toApi(),
      },
    );

    return (
      users: result.data.map((e) => ManagedUser.fromJson(e as Map<String, dynamic>)).toList(),
      pagination: result.pagination != null ? Pagination.fromJson(result.pagination!) : null,
    );
  }

  Future<ManagedUser> create(CreateApplicationUserRequest request) async {
    final data = await _apiClient.post('/master/users', data: request.toJson());
    return ManagedUser.fromJson(data as Map<String, dynamic>);
  }

  Future<ManagedUser> update(String id, UpdateApplicationUserRequest request) async {
    final data = await _apiClient.patch('/master/users/$id', data: request.toJson());
    return ManagedUser.fromJson(data as Map<String, dynamic>);
  }
}

final masterUserRepositoryProvider = Provider<MasterUserRepository>((ref) {
  return MasterUserRepository(ref.watch(apiClientProvider));
});
