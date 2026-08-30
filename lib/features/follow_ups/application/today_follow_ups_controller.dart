import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/follow_up_repository.dart';
import 'today_follow_ups_state.dart';

/// Owns the dashboard's Today's Follow-ups list (`GET /follow-ups/today`,
/// CLAUDE.md Phase 16 Part 6). Not paginated and not filtered by role —
/// "today" is already a small, backend-bounded set. "Today" itself is
/// computed entirely server-side; this controller never calculates it.
class TodayFollowUpsController extends Notifier<TodayFollowUpsState> {
  @override
  TodayFollowUpsState build() {
    Future.microtask(refresh);
    return const TodayFollowUpsState();
  }

  Future<void> refresh() async {
    state = const TodayFollowUpsState(status: TodayFollowUpsStatus.loading);
    try {
      final repository = ref.read(followUpRepositoryProvider);
      final followUps = await repository.today();
      state = TodayFollowUpsState(
        status: followUps.isEmpty ? TodayFollowUpsStatus.empty : TodayFollowUpsStatus.data,
        followUps: followUps,
      );
    } on AppException catch (e) {
      state = TodayFollowUpsState(status: TodayFollowUpsStatus.error, errorMessage: e.message);
    } catch (_) {
      state = TodayFollowUpsState(status: TodayFollowUpsStatus.error, errorMessage: const UnknownException().message);
    }
  }
}

final todayFollowUpsControllerProvider = NotifierProvider<TodayFollowUpsController, TodayFollowUpsState>(
  TodayFollowUpsController.new,
);
