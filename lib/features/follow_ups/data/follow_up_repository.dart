import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import 'models/create_follow_up_request.dart';
import 'models/follow_up.dart';
import 'models/today_follow_up.dart';
import 'models/update_follow_up_request.dart';

/// Data access for Follow-ups. Talks only to [ApiClient] (CLAUDE.md
/// section 7). Backed by openapi.yaml's `Follow-ups` endpoints (Phase 16A):
/// `GET/POST /inquiries/{inquiryId}/follow-ups`,
/// `PATCH /inquiries/{inquiryId}/follow-ups/{followUpId}`,
/// `GET /follow-ups/today` — all `applicationBearer`.
class FollowUpRepository {
  FollowUpRepository(this._apiClient);

  final ApiClient _apiClient;

  /// The backend returns these already sorted `scheduledAt` ascending
  /// (openapi.yaml description) — not re-sorted here (CLAUDE.md Phase 16
  /// Part 9: don't duplicate backend ordering/date logic).
  Future<List<FollowUp>> listForInquiry(String inquiryId) async {
    final data = await _apiClient.get('/inquiries/$inquiryId/follow-ups');
    return (data as List).map((e) => FollowUp.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<FollowUp> create(String inquiryId, CreateFollowUpRequest request) async {
    final data = await _apiClient.post('/inquiries/$inquiryId/follow-ups', data: request.toJson());
    return FollowUp.fromJson(data as Map<String, dynamic>);
  }

  Future<FollowUp> update(String inquiryId, String followUpId, UpdateFollowUpRequest request) async {
    final data = await _apiClient.patch('/inquiries/$inquiryId/follow-ups/$followUpId', data: request.toJson());
    return FollowUp.fromJson(data as Map<String, dynamic>);
  }

  /// `GET /follow-ups/today` — not paginated; "today" is a small,
  /// naturally bounded set (openapi.yaml description). "Today" itself is
  /// computed entirely server-side — Flutter never calculates it.
  Future<List<TodayFollowUp>> today({FollowUpStatus? status}) async {
    final data = await _apiClient.get(
      '/follow-ups/today',
      queryParameters: {if (status != null) 'status': status.toApi()},
    );
    return (data as List).map((e) => TodayFollowUp.fromJson(e as Map<String, dynamic>)).toList();
  }
}

final followUpRepositoryProvider = Provider<FollowUpRepository>((ref) {
  return FollowUpRepository(ref.watch(apiClientProvider));
});
