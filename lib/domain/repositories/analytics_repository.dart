import '../entities/analytics_result.dart';

abstract interface class AnalyticsRepository {
  Future<AnalyticsResult> refreshAnalytics({DateTime? now});
}
