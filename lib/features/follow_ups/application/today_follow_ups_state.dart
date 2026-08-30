import '../data/models/today_follow_up.dart';

enum TodayFollowUpsStatus { loading, data, empty, error }

class TodayFollowUpsState {
  const TodayFollowUpsState({
    this.status = TodayFollowUpsStatus.loading,
    this.followUps = const [],
    this.errorMessage,
  });

  final TodayFollowUpsStatus status;
  final List<TodayFollowUp> followUps;
  final String? errorMessage;
}
