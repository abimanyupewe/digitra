import 'package:digitra/data/database/app_database.dart';
import 'package:digitra/data/datasources/android_usage_datasource.dart';
import 'package:digitra/data/datasources/fake_usage_data_source.dart';
import 'package:digitra/data/repositories/usage_repository_impl.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('collects usage once and ignores duplicate intervals', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.utc(2026, 1, 10, 12);
    final dataSource = FakeUsageDataSource(
      installedApps: const [
        InstalledApp(
          packageName: 'com.example.one',
          appName: 'One',
          isSystemApp: false,
        ),
      ],
      events: [
        RawUsageEvent(
          packageName: 'com.example.one',
          type: RawUsageEventType.foreground,
          timestamp: now.subtract(const Duration(hours: 2)),
        ),
        RawUsageEvent(
          packageName: 'com.example.digitra',
          type: RawUsageEventType.foreground,
          timestamp: now.subtract(const Duration(hours: 1)),
        ),
        RawUsageEvent(
          packageName: 'com.example.one',
          type: RawUsageEventType.background,
          timestamp: now.subtract(const Duration(minutes: 30)),
        ),
        RawUsageEvent(
          packageName: 'com.example.digitra',
          type: RawUsageEventType.background,
          timestamp: now.subtract(const Duration(minutes: 30)),
        ),
      ],
    );
    final repository = UsageRepositoryImpl(
      db,
      dataSource,
      excludedPackage: 'com.example.digitra',
    );

    final first = await repository.collectUsage(now: now);
    expect(first.recordsStored, 1);
    expect(first.appsStored, 1);

    final applications = await db.select(db.applications).get();
    expect(applications.single.packageName, 'com.example.one');
    expect(applications.single.appName, 'One');

    final records = await db.select(db.usageRecords).get();
    expect(records.single.durationSeconds, 60 * 60);

    final second = await repository.collectUsage(now: now);
    expect(second.recordsStored, 0);
    expect(await db.select(db.usageRecords).get(), hasLength(1));
  });
}
