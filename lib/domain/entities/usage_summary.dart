class UsageSummary {
  const UsageSummary({
    required this.start,
    required this.end,
    required this.totalDuration,
  });

  final DateTime start;
  final DateTime end;
  final Duration totalDuration;
}
