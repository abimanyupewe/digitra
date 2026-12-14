import 'app_usage.dart';

class DailyUsage {
  const DailyUsage({required this.date, required this.duration});

  final DateTime date;
  final Duration duration;
}

class DashboardData {
  const DashboardData({
    required this.todayDuration,
    required this.daily,
    required this.applications,
    required this.lastUpdated,
  });

  final Duration todayDuration;
  final List<DailyUsage> daily;
  final List<AppUsage> applications;
  final DateTime? lastUpdated;

  bool get isEmpty =>
      todayDuration == Duration.zero &&
      daily.every((day) => day.duration == Duration.zero) &&
      applications.isEmpty;
}
