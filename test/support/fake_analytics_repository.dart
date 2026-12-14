import 'package:digitra/domain/entities/analytics_result.dart';
import 'package:digitra/domain/repositories/analytics_repository.dart';

class FakeAnalyticsRepository implements AnalyticsRepository {
  const FakeAnalyticsRepository();

  @override
  Future<AnalyticsResult> refreshAnalytics({DateTime? now}) async {
    return const AnalyticsResult(
      totalDuration: Duration.zero,
      appUsage: [],
      daily: [],
      weekly: [],
      sessions: [],
      sessionCount: 0,
      totalSession: Duration.zero,
      averageSession: Duration.zero,
      longestSession: Duration.zero,
    );
  }
}
