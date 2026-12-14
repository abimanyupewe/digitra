import 'package:drift/drift.dart';

import '../../domain/entities/collection_result.dart';
import '../../domain/repositories/usage_repository.dart';
import '../database/app_database.dart';
import '../datasources/android_usage_datasource.dart';
import '../services/usage_event_normalizer.dart';

class UsageRepositoryImpl implements UsageRepository {
  UsageRepositoryImpl(this._db, this._dataSource, {this.excludedPackage});

  // shortcut: a 7-day initial window is fetched in one channel call; paginate
  // or move to a background isolate if larger ranges are needed.
  static const _initialWindow = Duration(days: 7);
  static const _overlapWindow = Duration(minutes: 5);
  static const _deletedAtKey = 'usage_data_deleted_at';

  final AppDatabase _db;
  final AndroidUsageDataSource _dataSource;
  final String? excludedPackage;

  @override
  Future<CollectionResult> collectUsage({DateTime? now}) async {
    final collectedAt = (now ?? DateTime.now()).toUtc();
    final periodStart = await _collectionStart(collectedAt);

    final installedApps = await _dataSource.getInstalledApps();
    final events = await _dataSource.getUsageEvents(
      start: periodStart,
      end: collectedAt,
    );
    final intervals = normalizeUsageEvents(
      events,
      excludedPackage: excludedPackage,
      windowEnd: collectedAt,
    );

    final installedByPackage = {
      for (final app in installedApps) app.packageName: app,
    };
    final apps = <String, InstalledApp>{};
    for (final interval in intervals) {
      apps[interval.packageName] =
          installedByPackage[interval.packageName] ??
          InstalledApp(
            packageName: interval.packageName,
            appName: interval.packageName,
            isSystemApp: false,
          );
    }

    final before = await _recordCount();
    await _db.transaction(() async {
      final appIds = <String, int>{};
      for (final app in apps.values) {
        appIds[app.packageName] = await _upsertApplication(app, collectedAt);
      }

      for (final interval in intervals) {
        if (interval.duration.inSeconds <= 0) continue;
        final appId = appIds[interval.packageName];
        if (appId == null) continue;

        await _db
            .into(_db.usageRecords)
            .insert(
              UsageRecordsCompanion.insert(
                applicationId: appId,
                startTime: interval.start,
                endTime: interval.end,
                durationSeconds: interval.duration.inSeconds,
                recordedAt: collectedAt,
              ),
              mode: InsertMode.insertOrIgnore,
            );
      }
    });
    final after = await _recordCount();

    return CollectionResult(
      periodStart: periodStart,
      periodEnd: collectedAt,
      collectedAt: collectedAt,
      appsStored: apps.length,
      recordsStored: after - before,
    );
  }

  Future<DateTime> _collectionStart(DateTime now) async {
    final deletedAt = await _deletedAt();
    final last =
        await (_db.select(_db.usageRecords)
              ..orderBy([(table) => OrderingTerm.desc(table.endTime)])
              ..limit(1))
            .getSingleOrNull();
    if (last == null) {
      final initial = now.subtract(_initialWindow);
      return deletedAt != null && deletedAt.isAfter(initial)
          ? deletedAt
          : initial;
    }

    final start = last.endTime.subtract(_overlapWindow);
    if (deletedAt != null && start.isBefore(deletedAt)) return deletedAt;
    return start.isAfter(now) ? now.subtract(_overlapWindow) : start;
  }

  Future<DateTime?> _deletedAt() async {
    final row =
        await (_db.select(_db.appSettings)
              ..where((table) => table.settingKey.equals(_deletedAtKey)))
            .getSingleOrNull();
    final value = row?.settingValue;
    if (value == null) return null;
    return DateTime.tryParse(value)?.toUtc();
  }

  @override
  Future<void> deleteUsageData({DateTime? now}) async {
    final deletedAt = (now ?? DateTime.now()).toUtc();
    await _db.transaction(() async {
      await _db.delete(_db.usageSessions).go();
      await _db.delete(_db.usageSummaries).go();
      await _db.delete(_db.usageRecords).go();
      await _db
          .into(_db.appSettings)
          .insert(
            AppSettingsCompanion.insert(
              settingKey: _deletedAtKey,
              settingValue: deletedAt.toIso8601String(),
              updatedAt: deletedAt,
            ),
            mode: InsertMode.insertOrReplace,
          );
    });
  }

  Future<int> _upsertApplication(InstalledApp app, DateTime updatedAt) async {
    await _db
        .into(_db.applications)
        .insert(
          ApplicationsCompanion.insert(
            packageName: app.packageName,
            appName: app.appName,
            isSystemApp: Value(app.isSystemApp),
            createdAt: updatedAt,
            updatedAt: updatedAt,
          ),
          mode: InsertMode.insertOrIgnore,
        );

    final row = await (_db.select(
      _db.applications,
    )..where((table) => table.packageName.equals(app.packageName))).getSingle();

    if (row.appName != app.appName || row.isSystemApp != app.isSystemApp) {
      await (_db.update(
        _db.applications,
      )..where((table) => table.id.equals(row.id))).write(
        ApplicationsCompanion(
          appName: Value(app.appName),
          isSystemApp: Value(app.isSystemApp),
          updatedAt: Value(updatedAt),
        ),
      );
    }
    return row.id;
  }

  Future<int> _recordCount() async {
    final count = _db.usageRecords.id.count();
    final query = _db.selectOnly(_db.usageRecords)..addColumns([count]);
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }
}
