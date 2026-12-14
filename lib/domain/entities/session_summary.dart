class SessionSummary {
  const SessionSummary({
    required this.packageName,
    required this.start,
    required this.end,
    required this.duration,
  });

  final String packageName;
  final DateTime start;
  final DateTime end;
  final Duration duration;
}
