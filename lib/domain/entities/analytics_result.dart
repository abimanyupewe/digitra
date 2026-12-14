import 'app_usage.dart';
import 'session_summary.dart';
import 'usage_summary.dart';

class AnalyticsResult {
  const AnalyticsResult({
    required this.totalDuration,
    required this.appUsage,
    required this.daily,
    required this.weekly,
    required this.sessions,
    required this.sessionCount,
    required this.totalSession,
    required this.averageSession,
    required this.longestSession,
  });

  final Duration totalDuration;
  final List<AppUsage> appUsage;
  final List<UsageSummary> daily;
  final List<UsageSummary> weekly;
  final List<SessionSummary> sessions;
  final int sessionCount;
  final Duration totalSession;
  final Duration averageSession;
  final Duration longestSession;
}
