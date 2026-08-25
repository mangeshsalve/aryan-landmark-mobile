import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import 'models/application_user_summary.dart';

/// Minimal read access to `GET /users`, used only to power the assignment
/// picker in `POST /inquiries/{id}/assign`. Deliberately not a full Users
/// feature — no create/update, no pagination UI, just enough to search
/// and pick an APPLICATION_USER.
class ApplicationUserRepository {
  ApplicationUserRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<List<ApplicationUserSummary>> search(String query) async {
    final result = await _apiClient.getList(
      '/users',
      queryParameters: {
        'page': 1,
        'pageSize': 20,
        'status': 'ACTIVE',
        if (query.trim().isNotEmpty) 'search': query.trim(),
      },
    );
    return result.data.map((e) => ApplicationUserSummary.fromJson(e as Map<String, dynamic>)).toList();
  }
}

final applicationUserRepositoryProvider = Provider<ApplicationUserRepository>((ref) {
  return ApplicationUserRepository(ref.watch(apiClientProvider));
});
