import 'android_usage_datasource.dart';

class FakeUsageDataSource extends AndroidUsageDataSource {
  FakeUsageDataSource({
    this.permissionGranted = true,
    List<InstalledApp>? installedApps,
    this.events,
  }) : installedApps = installedApps ?? _sampleApps;

  static const _sampleApps = [
    InstalledApp(
      packageName: 'com.example.fake',
      appName: 'Fake App',
      isSystemApp: false,
    ),
  ];

  bool permissionGranted;
  List<InstalledApp> installedApps;
  List<RawUsageEvent>? events;

  @override
  Future<bool> checkUsagePermission() async => permissionGranted;

  @override
  Future<void> openUsageSettings() async {}

  @override
  Future<List<InstalledApp>> getInstalledApps() async => installedApps;

  @override
  Future<List<RawUsageEvent>> getUsageEvents({
    required DateTime start,
    required DateTime end,
  }) async {
    final source = events ?? _sampleEvents(DateTime.now().toUtc());
    return source
        .where(
          (event) =>
              !event.timestamp.isBefore(start) &&
              !event.timestamp.isAfter(end),
        )
        .toList();
  }

  List<RawUsageEvent> _sampleEvents(DateTime now) {
    return [
      RawUsageEvent(
        packageName: 'com.example.fake',
        type: RawUsageEventType.foreground,
        timestamp: now.subtract(const Duration(hours: 2)),
      ),
      RawUsageEvent(
        packageName: 'com.example.fake',
        type: RawUsageEventType.background,
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
    ];
  }
}
