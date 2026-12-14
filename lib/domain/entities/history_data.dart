import 'app_usage.dart';
import 'history_period.dart';
import 'usage_summary.dart';

class HistoryData {
  const HistoryData({
    required this.period,
    required this.totalDuration,
    required this.periods,
    required this.applications,
  });

  final HistoryPeriod period;
  final Duration totalDuration;
  final List<UsageSummary> periods;
  final List<AppUsage> applications;

  bool get isEmpty =>
      totalDuration == Duration.zero && applications.isEmpty;
}
