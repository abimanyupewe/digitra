import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digitra/data/database/app_database.dart';

void main() {
  test('drift: insert and read all MVP tables', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.utc(2026, 12, 14, 8);
    final appId = await db.into(db.applications).insert(
          ApplicationsCompanion.insert(
            packageName: 'com.example.app',
            appName: 'Example',
            createdAt: now,
            updatedAt: now,
          ),
        );

    await db.into(db.usageRecords).insert(
          UsageRecordsCompanion.insert(
            applicationId: appId,
            startTime: now,
            endTime: now.add(const Duration(minutes: 5)),
            durationSeconds: 300,
            recordedAt: now,
          ),
        );
    await db.into(db.usageSummaries).insert(
          UsageSummariesCompanion.insert(
            periodType: 'daily',
            periodStart: now,
            periodEnd: now.add(const Duration(days: 1)),
            generatedAt: now,
          ),
        );
    await db.into(db.usageSessions).insert(
          UsageSessionsCompanion.insert(
            applicationId: appId,
            startTime: now,
            endTime: now.add(const Duration(minutes: 5)),
            durationSeconds: 300,
            createdAt: now,
          ),
        );
    await db.into(db.appSettings).insert(
          AppSettingsCompanion.insert(
            settingKey: 'theme_mode',
            settingValue: 'system',
            updatedAt: now,
          ),
        );

    expect(await db.select(db.applications).get(), hasLength(1));
    expect(await db.select(db.usageRecords).get(), hasLength(1));
    expect(await db.select(db.usageSummaries).get(), hasLength(1));
    expect(await db.select(db.usageSessions).get(), hasLength(1));
    expect(await db.select(db.appSettings).get(), hasLength(1));
  });

  test('drift: duplicate application package is rejected', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final now = DateTime.utc(2026, 12, 14, 8);
    final companion = ApplicationsCompanion.insert(
      packageName: 'com.example.app',
      appName: 'Example',
      createdAt: now,
      updatedAt: now,
    );

    await db.into(db.applications).insert(companion);
    expect(
      () => db.into(db.applications).insert(companion),
      throwsA(anything),
    );
  });
}
