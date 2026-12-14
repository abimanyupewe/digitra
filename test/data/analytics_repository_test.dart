import 'package:digitra/data/database/app_database.dart';
import 'package:digitra/data/repositories/analytics_repository_impl.dart';
import 'package:digitra/src/rust/api/analytics.dart' as rust;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('maps analytics and rebuilds summaries idempotently', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.utc(2026, 1, 10, 12);
    final appId = await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            packageName: 'app.a',
            appName: 'App A',
            createdAt: now,
            updatedAt: now,
          ),
        );
    await db
        .into(db.usageRecords)
        .insert(
          UsageRecordsCompanion.insert(
            applicationId: appId,
            startTime: now.subtract(const Duration(hours: 1)),
            endTime: now,
            durationSeconds: 3600,
            recordedAt: now,
          ),
        );

    List<rust.UsageRecordInput>? captured;
    var offset = -1;
    final repository = AnalyticsRepositoryImpl(
      db,
      analyze: ({required records, required utcOffsetMinutes}) async {
        captured = records;
        offset = utcOffsetMinutes;
        final dayStart = DateTime.utc(2026, 1, 10).millisecondsSinceEpoch;
        final weekStart = DateTime.utc(2026, 1, 5).millisecondsSinceEpoch;
        return rust.UsageAnalyticsResult(
          totalSeconds: 3600,
          appUsage: const [
            rust.AppUsageResult(packageName: 'app.a', totalSeconds: 3600),
          ],
          daily: [
            rust.PeriodUsageResult(
              periodStartMillis: dayStart,
              periodEndMillis: dayStart + 86400000,
              totalSeconds: 3600,
            ),
          ],
          weekly: [
            rust.PeriodUsageResult(
              periodStartMillis: weekStart,
              periodEndMillis: weekStart + 7 * 86400000,
              totalSeconds: 3600,
            ),
          ],
          sessions: [
            rust.SessionResult(
              packageName: 'app.a',
              startMillis: now
                  .subtract(const Duration(hours: 1))
                  .millisecondsSinceEpoch,
              endMillis: now.millisecondsSinceEpoch,
              durationSeconds: 3600,
            ),
          ],
          sessionCount: 1,
          totalSessionSeconds: 3600,
          averageSessionSeconds: 3600,
          longestSessionSeconds: 3600,
        );
      },
    );

    final result = await repository.refreshAnalytics(now: now);

    expect(captured, hasLength(1));
    expect(captured!.single.packageName, 'app.a');
    expect(offset, 0);
    expect(result.totalDuration, const Duration(hours: 1));
    expect(result.appUsage.single.appName, 'App A');
    expect(result.daily.single.totalDuration, const Duration(hours: 1));
    expect(result.weekly.single.start, DateTime.utc(2026, 1, 5));
    expect(result.sessions.single.duration, const Duration(hours: 1));
    expect(result.sessionCount, 1);
    expect(result.totalSession, const Duration(hours: 1));

    expect(await db.select(db.usageSummaries).get(), hasLength(2));
    expect(await db.select(db.usageSessions).get(), hasLength(1));

    await repository.refreshAnalytics(now: now);
    expect(await db.select(db.usageSummaries).get(), hasLength(2));
    expect(await db.select(db.usageSessions).get(), hasLength(1));
  });
}
