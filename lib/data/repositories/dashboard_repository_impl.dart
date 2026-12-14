import 'package:drift/drift.dart';

import '../../domain/entities/app_usage.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../database/app_database.dart' as db;

class DashboardRepositoryImpl implements DashboardRepository {
  DashboardRepositoryImpl(this._db);

  static const _trendDays = 7;

  final db.AppDatabase _db;

  @override
  Future<DashboardData> loadDashboard({DateTime? now}) async {
    final localNow = now ?? DateTime.now();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final days = List.generate(
      _trendDays,
      (index) => today.subtract(Duration(days: _trendDays - 1 - index)),
    );
    final start = days.first.toUtc();
    final end = today.add(const Duration(days: 1)).toUtc();

    final summaryRows = await (_db.select(_db.usageSummaries)
          ..where(
            (table) =>
                table.periodType.equals('daily') &
                table.periodStart.isBiggerOrEqualValue(start) &
                table.periodStart.isSmallerThanValue(end),
          ))
        .get();
    final byDay = <DateTime, Duration>{
      for (final row in summaryRows)
        _dayKey(row.periodStart.toLocal()): Duration(
          seconds: row.totalDurationSeconds,
        ),
    };
    final daily = days
        .map(
          (day) => DailyUsage(
            date: day,
            duration: byDay[day] ?? Duration.zero,
          ),
        )
        .toList();

    final latest = await (_db.select(_db.usageSummaries)
          ..orderBy([(table) => OrderingTerm.desc(table.generatedAt)])
          ..limit(1))
        .getSingleOrNull();

    final totalDuration = _db.usageRecords.durationSeconds.sum();
    final appQuery = _db.selectOnly(_db.usageRecords).join([
      innerJoin(
        _db.applications,
        _db.applications.id.equalsExp(_db.usageRecords.applicationId),
      ),
    ]);
    appQuery
      ..addColumns([
        _db.applications.packageName,
        _db.applications.appName,
        totalDuration,
      ])
      ..where(
        _db.usageRecords.startTime.isBiggerOrEqualValue(start) &
            _db.usageRecords.startTime.isSmallerThanValue(end),
      )
      ..groupBy([
        _db.applications.id,
        _db.applications.packageName,
        _db.applications.appName,
      ])
      ..orderBy([OrderingTerm.desc(totalDuration)]);
    final appRows = await appQuery.get();

    final applications = appRows
        .map(
          (row) => AppUsage(
            packageName: row.read(_db.applications.packageName) ?? '',
            appName: row.read(_db.applications.appName) ?? '',
            duration: Duration(
              seconds: row.read(totalDuration) ?? 0,
            ),
          ),
        )
        .where((app) => app.packageName.isNotEmpty)
        .toList();

    return DashboardData(
      todayDuration: daily.last.duration,
      daily: daily,
      applications: applications,
      lastUpdated: latest?.generatedAt,
    );
  }

  DateTime _dayKey(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
