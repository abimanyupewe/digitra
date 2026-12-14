import 'package:drift/drift.dart';

import '../../domain/entities/app_usage.dart';
import '../../domain/entities/history_data.dart';
import '../../domain/entities/history_period.dart';
import '../../domain/entities/usage_summary.dart';
import '../../domain/repositories/history_repository.dart';
import '../database/app_database.dart' as db;

class HistoryRepositoryImpl implements HistoryRepository {
  HistoryRepositoryImpl(this._db);

  static const _dailyCount = 7;
  static const _weeklyCount = 8;

  final db.AppDatabase _db;

  @override
  Future<HistoryData> loadHistory(
    HistoryPeriod period, {
    DateTime? now,
  }) async {
    final localNow = now ?? DateTime.now();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final starts = switch (period) {
      HistoryPeriod.daily => List.generate(
        _dailyCount,
        (index) => today.subtract(Duration(days: _dailyCount - 1 - index)),
      ),
      HistoryPeriod.weekly => _weeks(today),
    };
    final periodLength = period == HistoryPeriod.daily
        ? const Duration(days: 1)
        : const Duration(days: 7);
    final start = starts.first;
    final end = starts.last.add(periodLength);

    final summaryRows =
        await (_db.select(_db.usageSummaries)..where(
              (table) =>
                  table.periodType.equals(period.name) &
                  table.periodStart.isBiggerOrEqualValue(start.toUtc()) &
                  table.periodStart.isSmallerThanValue(end.toUtc()),
            ))
            .get();
    final byStart = {
      for (final row in summaryRows)
        _dayKey(row.periodStart.toLocal()): Duration(
          seconds: row.totalDurationSeconds,
        ),
    };
    final periods = starts
        .map(
          (periodStart) => UsageSummary(
            start: periodStart,
            end: periodStart.add(periodLength),
            totalDuration: byStart[periodStart] ?? Duration.zero,
          ),
        )
        .toList();
    final totalDuration = periods.fold(
      Duration.zero,
      (total, item) => total + item.totalDuration,
    );

    final durationSum = _db.usageRecords.durationSeconds.sum();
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
        durationSum,
      ])
      ..where(
        _db.usageRecords.startTime.isBiggerOrEqualValue(start.toUtc()) &
            _db.usageRecords.startTime.isSmallerThanValue(end.toUtc()),
      )
      ..groupBy([
        _db.applications.id,
        _db.applications.packageName,
        _db.applications.appName,
      ])
      ..orderBy([OrderingTerm.desc(durationSum)]);
    final appRows = await appQuery.get();

    final applications = appRows
        .map(
          (row) => AppUsage(
            packageName: row.read(_db.applications.packageName) ?? '',
            appName: row.read(_db.applications.appName) ?? '',
            duration: Duration(seconds: row.read(durationSum) ?? 0),
          ),
        )
        .where((app) => app.packageName.isNotEmpty)
        .toList();

    return HistoryData(
      period: period,
      totalDuration: totalDuration,
      periods: periods,
      applications: applications,
    );
  }

  List<DateTime> _weeks(DateTime today) {
    final currentWeek = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(
      _weeklyCount,
      (index) => currentWeek.subtract(
        Duration(days: 7 * (_weeklyCount - 1 - index)),
      ),
    );
  }

  DateTime _dayKey(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }
}
