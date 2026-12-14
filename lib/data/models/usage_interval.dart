class UsageInterval {
  const UsageInterval({
    required this.packageName,
    required this.start,
    required this.end,
  });

  final String packageName;
  final DateTime start;
  final DateTime end;

  Duration get duration => end.difference(start);
}
