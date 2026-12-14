class CollectionResult {
  const CollectionResult({
    required this.periodStart,
    required this.periodEnd,
    required this.collectedAt,
    required this.appsStored,
    required this.recordsStored,
  });

  final DateTime periodStart;
  final DateTime periodEnd;
  final DateTime collectedAt;
  final int appsStored;
  final int recordsStored;

  bool get isEmpty => recordsStored == 0;
}
