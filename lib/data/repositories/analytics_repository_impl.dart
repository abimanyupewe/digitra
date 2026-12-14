import 'package:drift/drift.dart';

import '../../domain/entities/analytics_result.dart';
import '../../domain/entities/app_usage.dart';
import '../../domain/entities/session_summary.dart';
import '../../domain/entities/usage_summary.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../src/rust/api/analytics.dart' as rust;
import '../database/app_database.dart' as db;

typedef AnalyzeUsage = Future<rust.UsageAnalyticsResult> Function({
  required List<rust.UsageRecordInput> records,
  required int utcOffsetMinutes,
});

Future<rust.UsageAnalyticsResult> _defaultAnalyze({
  required List<rust.UsageRecordInput> records,
  required int utcOffsetMinutes,
}) {
  return rust.analyzeUsage(
    records: records,
    utcOffsetMinutes: utcOffsetMinutes,
  );
}

class AnalyticsRepositoryImpl implements AnalyticsRepository {
  AnalyticsRepositoryImpl(this._db, {AnalyzeUsage? analyze})
    : _analyze = analyze ?? _defaultAnalyze;

  final db.AppDatabase _db;
  final AnalyzeUsage _analyze;

  @override
  Future<AnalyticsResult> refreshAnalytics({DateTime? now}) async {
    final localNow = now ?? DateTime.now();
    final generatedAt = localNow.toUtc();

    // shortcut: all records are loaded into memory; introduce a rolling window
    // or streaming aggregation if history grows beyond MVP size.
    final query = _db.select(_db.usageRecords).join([
      innerJoin(
        _db.applications,
        _db.applications.id.equalsExp(_db.usageRecords.applicationId),
      ),
    ]);
    query.orderBy([OrderingTerm.asc(_db.usageRecords.startTime)]);
    final rows = await query.get();

    final records = <rust.UsageRecordInput>[];
    final appNames = <String, String>{};
    for (final row in rows) {
      final record = row.readTable(_db.usageRecords);
      final application = row.readTable(_db.applications);
      appNames[application.packageName] = application.appName;
      records.add(
        rust.UsageRecordInput(
          packageName: application.packageName,
          startMillis: record.startTime.millisecondsSinceEpoch,
          endMillis: record.endTime.millisecondsSinceEpoch,
        ),
      );
    }

    // shortcut: one current UTC offset is applied to all history; DST zones
    // need per-record offsets.
    final result = await _analyze(
      records: records,
      utcOffsetMinutes: localNow.timeZoneOffset.inMinutes,
    );
    await _persist(result, generatedAt);

    return AnalyticsResult(
      totalDuration: Duration(seconds: result.totalSeconds.toInt()),
      appUsage: result.appUsage
          .map(
            (app) => AppUsage(
              packageName: app.packageName,
              appName: appNames[app.packageName] ?? app.packageName,
              duration: Duration(seconds: app.totalSeconds.toInt()),
            ),
          )
          .toList(),
      daily: result.daily
          .map(
            (period) => UsageSummary(
              start: _date(period.periodStartMillis),
              end: _date(period.periodEndMillis),
              totalDuration: Duration(seconds: period.totalSeconds.toInt()),
            ),
          )
          .toList(),
      weekly: result.weekly
          .map(
            (period) => UsageSummary(
              start: _date(period.periodStartMillis),
              end: _date(period.periodEndMillis),
              totalDuration: Duration(seconds: period.totalSeconds.toInt()),
            ),
          )
          .toList(),
      sessions: result.sessions
          .map(
            (session) => SessionSummary(
              packageName: session.packageName,
              start: _date(session.startMillis),
              end: _date(session.endMillis),
              duration: Duration(seconds: session.durationSeconds.toInt()),
            ),
          )
          .toList(),
      sessionCount: result.sessionCount.toInt(),
      totalSession: Duration(seconds: result.totalSessionSeconds.toInt()),
      averageSession: Duration(seconds: result.averageSessionSeconds.toInt()),
      longestSession: Duration(seconds: result.longestSessionSeconds.toInt()),
    );
  }

  Future<void> _persist(
    rust.UsageAnalyticsResult result,
    DateTime generatedAt,
  ) async {
    // Derived tables are rebuilt on every refresh so repeated runs stay
    // idempotent instead of appending duplicate periods or sessions.
    await _db.transaction(() async {
      await _db.delete(_db.usageSummaries).go();
      await _db.delete(_db.usageSessions).go();

      for (final period in result.daily) {
        await _db
            .into(_db.usageSummaries)
            .insert(
              db.UsageSummariesCompanion.insert(
                periodType: 'daily',
                periodStart: _date(period.periodStartMillis),
                periodEnd: _date(period.periodEndMillis),
                totalDurationSeconds: Value(period.totalSeconds.toInt()),
                generatedAt: generatedAt,
              ),
            );
      }
      for (final period in result.weekly) {
        await _db
            .into(_db.usageSummaries)
            .insert(
              db.UsageSummariesCompanion.insert(
                periodType: 'weekly',
                periodStart: _date(period.periodStartMillis),
                periodEnd: _date(period.periodEndMillis),
                totalDurationSeconds: Value(period.totalSeconds.toInt()),
                generatedAt: generatedAt,
              ),
            );
      }

      final applications = await _db.select(_db.applications).get();
      final appIds = {
        for (final application in applications)
          application.packageName: application.id,
      };
      for (final session in result.sessions) {
        final appId = appIds[session.packageName];
        if (appId == null) continue;
        await _db
            .into(_db.usageSessions)
            .insert(
              db.UsageSessionsCompanion.insert(
                applicationId: appId,
                startTime: _date(session.startMillis),
                endTime: _date(session.endMillis),
                durationSeconds: session.durationSeconds.toInt(),
                createdAt: generatedAt,
              ),
            );
      }
    });
  }

  DateTime _date(int millis) {
    return DateTime.fromMillisecondsSinceEpoch(millis, isUtc: true);
  }
}
