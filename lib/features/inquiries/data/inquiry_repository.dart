import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers/core_providers.dart';
import '../../../shared/models/pagination.dart';
import 'models/assignment.dart';
import 'models/create_inquiry_request.dart';
import 'models/inquiry.dart';
import 'models/inquiry_match.dart';
import 'models/update_inquiry_request.dart';

/// Data access for inquiries. Talks only to [ApiClient] (CLAUDE.md
/// section 7). Backed by openapi.yaml's `Inquiries`/`Inquiry Assignments`
/// endpoints — see the Phase 6 report for the exact list.
class InquiryRepository {
  InquiryRepository(this._apiClient);

  final ApiClient _apiClient;

  Future<({List<Inquiry> inquiries, Pagination? pagination})> list({
    required int page,
    int pageSize = 20,
    InquiryStatus? status,
    InquiryPriority? priority,
    String? assignedToUserId,
    String? handledByUserId,
    String? customerId,
    String? propertyId,
  }) async {
    final result = await _apiClient.getList(
      '/inquiries',
      queryParameters: {
        'page': page,
        'pageSize': pageSize,
        if (status != null) 'status': status.toApi(),
        if (priority != null) 'priority': priority.toApi(),
        'assignedToUserId': ?assignedToUserId,
        'handledByUserId': ?handledByUserId,
        'customerId': ?customerId,
        'propertyId': ?propertyId,
      },
    );

    return (
      inquiries: result.data.map((e) => Inquiry.fromJson(e as Map<String, dynamic>)).toList(),
      pagination: result.pagination != null ? Pagination.fromJson(result.pagination!) : null,
    );
  }

  Future<Inquiry> getById(String id) async {
    final data = await _apiClient.get('/inquiries/$id');
    return Inquiry.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Assignment>> getAssignmentHistory(String id) async {
    final data = await _apiClient.get('/inquiries/$id/assignments');
    return (data as List).map((e) => Assignment.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// `GET /inquiries/{inquiryId}/matches` — bidirectional (Phase 19A): a
  /// SELLER source inquiry returns matching BUYER inquiries and vice
  /// versa, decided server-side from the source inquiry's own `type`.
  /// The backend computes and sorts the score (location 50% + pincode
  /// 30% + budget 20%, >= 70 only); Flutter never recalculates it
  /// (CLAUDE.md Phase 12 Part 2, Phase 19B).
  Future<List<InquiryMatch>> getMatches(String id) async {
    final data = await _apiClient.get('/inquiries/$id/matches');
    return (data as List).map((e) => InquiryMatch.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Inquiry> create(CreateInquiryRequest request) async {
    final data = await _apiClient.post('/inquiries', data: request.toJson());
    return Inquiry.fromJson(data as Map<String, dynamic>);
  }

  Future<Inquiry> update(String id, UpdateInquiryRequest request) async {
    final data = await _apiClient.patch('/inquiries/$id', data: request.toJson());
    return Inquiry.fromJson(data as Map<String, dynamic>);
  }

  Future<Inquiry> submit(String id) async {
    final data = await _apiClient.post('/inquiries/$id/submit');
    return Inquiry.fromJson(data as Map<String, dynamic>);
  }

  Future<Inquiry> assign(String id, {required String assignedToUserId, String? reason}) async {
    final data = await _apiClient.post(
      '/inquiries/$id/assign',
      data: {'assignedToUserId': assignedToUserId, if (reason != null && reason.isNotEmpty) 'reason': reason},
    );
    return Inquiry.fromJson(data as Map<String, dynamic>);
  }

  /// The `/public` endpoint's success response has no documented content
  /// schema (openapi.yaml only states `200: Updated inquiry` with no
  /// `content`), so the response body isn't parsed here — the caller
  /// re-fetches the inquiry via [getById] for the authoritative state.
  Future<void> setPublic(String id, bool isPublic) async {
    await _apiClient.patch('/inquiries/$id/public', data: {'isPublic': isPublic});
  }

  /// `DELETE /inquiries/{inquiryId}` — ADMIN only (Phase 18A). Cascades
  /// server-side to attachments, assignment history, and follow-ups;
  /// Flutter does not duplicate any of that.
  Future<void> delete(String id) async {
    await _apiClient.delete('/inquiries/$id');
  }
}

final inquiryRepositoryProvider = Provider<InquiryRepository>((ref) {
  return InquiryRepository(ref.watch(apiClientProvider));
});
