import 'package:digitra/data/database/app_database.dart';
import 'package:digitra/data/repositories/dashboard_repository_impl.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('loads today, trend, ranking, and last update time', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime(2026, 1, 10, 12);
    final today = DateTime(2026, 1, 10);
    final yesterday = DateTime(2026, 1, 9);

    final appA = await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            packageName: 'app.a',
            appName: 'App A',
            createdAt: now.toUtc(),
            updatedAt: now.toUtc(),
          ),
        );
    final appB = await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            packageName: 'app.b',
            appName: 'App B',
            createdAt: now.toUtc(),
            updatedAt: now.toUtc(),
          ),
        );
    await db
        .into(db.usageRecords)
        .insert(
          UsageRecordsCompanion.insert(
            applicationId: appA,
            startTime: now.subtract(const Duration(hours: 2)).toUtc(),
            endTime: now.subtract(const Duration(hours: 1)).toUtc(),
            durationSeconds: 3600,
            recordedAt: now.toUtc(),
          ),
        );
    await db
        .into(db.usageRecords)
        .insert(
          UsageRecordsCompanion.insert(
            applicationId: appB,
            startTime: now.subtract(const Duration(hours: 1)).toUtc(),
            endTime: now.toUtc(),
            durationSeconds: 1800,
            recordedAt: now.toUtc(),
          ),
        );
    await db
        .into(db.usageSummaries)
        .insert(
          UsageSummariesCompanion.insert(
            periodType: 'daily',
            periodStart: today.toUtc(),
            periodEnd: today.add(const Duration(days: 1)).toUtc(),
            totalDurationSeconds: const Value(3600),
            generatedAt: now.toUtc(),
          ),
        );
    await db
        .into(db.usageSummaries)
        .insert(
          UsageSummariesCompanion.insert(
            periodType: 'daily',
            periodStart: yesterday.toUtc(),
            periodEnd: today.toUtc(),
            totalDurationSeconds: const Value(1800),
            generatedAt: now.toUtc(),
          ),
        );

    final result = await DashboardRepositoryImpl(db).loadDashboard(now: now);

    expect(result.todayDuration, const Duration(hours: 1));
    expect(result.daily, hasLength(7));
    expect(result.daily.last.date, today);
    expect(result.daily[5].duration, const Duration(minutes: 30));
    expect(result.applications, hasLength(2));
    expect(result.applications.first.appName, 'App A');
    expect(result.applications.first.duration, const Duration(hours: 1));
    expect(result.applications.last.appName, 'App B');
    expect(result.lastUpdated!.toUtc(), now.toUtc());
  });

  test('empty database yields an empty dashboard', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final result = await DashboardRepositoryImpl(db)
        .loadDashboard(now: DateTime(2026, 1, 10, 12));

    expect(result.isEmpty, isTrue);
    expect(result.todayDuration, Duration.zero);
    expect(result.daily, hasLength(7));
    expect(result.applications, isEmpty);
    expect(result.lastUpdated, isNull);
  });
}
