import '../datasources/android_usage_datasource.dart';
import '../models/usage_interval.dart';

/// Turns raw Android foreground/background events into closed intervals.
/// An event without a matching close is dropped instead of inventing an end.
List<UsageInterval> normalizeUsageEvents(
  List<RawUsageEvent> events, {
  String? excludedPackage,
  DateTime? windowEnd,
}) {
  final sorted = List<RawUsageEvent>.of(events)
    ..sort((a, b) => a.timestamp.compareTo(b.timestamp));

  final intervals = <UsageInterval>[];
  String? activePackage;
  DateTime? activeStart;

  void close(DateTime end) {
    final packageName = activePackage;
    final start = activeStart;
    activePackage = null;
    activeStart = null;

    if (packageName == null || start == null || !end.isAfter(start)) return;
    if (packageName == excludedPackage) return;

    intervals.add(
      UsageInterval(packageName: packageName, start: start, end: end),
    );
  }

  for (final event in sorted) {
    switch (event.type) {
      case RawUsageEventType.foreground:
        if (activePackage == event.packageName) continue;
        close(event.timestamp);
        activePackage = event.packageName;
        activeStart = event.timestamp;
      case RawUsageEventType.background:
        if (activePackage == event.packageName) close(event.timestamp);
      case RawUsageEventType.screenOff:
      case RawUsageEventType.shutdown:
        close(event.timestamp);
      case RawUsageEventType.screenOn:
        break;
    }
  }

  if (windowEnd != null) close(windowEnd);
  return intervals;
}
