import 'package:digitra/app.dart';
import 'package:digitra/data/database/app_database.dart';
import 'package:digitra/data/datasources/android_usage_datasource.dart';
import 'package:digitra/data/datasources/fake_usage_data_source.dart';
import 'package:digitra/presentation/providers/app_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_analytics_repository.dart';

void main() {
  testWidgets('app shell switches between tabs', (tester) async {
    final db = await _createDatabase(onboardingCompleted: true);
    addTearDown(db.close);
    final dataSource = FakeUsageDataSource(permissionGranted: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(dataSource),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No usage data yet'), findsOneWidget);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('No usage history yet'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Granted'), findsOneWidget);
  });

  testWidgets('onboarding collects usage access before the shell', (
    tester,
  ) async {
    final db = await _createDatabase();
    addTearDown(db.close);
    final dataSource = FakeUsageDataSource(permissionGranted: false);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(dataSource),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Understand your digital habits.'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Allow Usage Access'), findsOneWidget);
    expect(find.text('Usage Access not granted'), findsOneWidget);

    dataSource.permissionGranted = true;
    await tester.tap(find.text('Check Again'));
    await tester.pumpAndSettle();

    expect(find.text('Refresh Data'), findsOneWidget);
  });

  testWidgets('revoked permission shows usage access guidance', (tester) async {
    final db = await _createDatabase(onboardingCompleted: true);
    addTearDown(db.close);
    final dataSource = FakeUsageDataSource(permissionGranted: true);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(dataSource),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    dataSource.permissionGranted = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();

    expect(find.text('Allow Usage Access'), findsOneWidget);
    expect(find.text('Usage Access revoked'), findsOneWidget);
  });

  testWidgets('refresh stores usage and reports success', (tester) async {
    final db = await _createDatabase(onboardingCompleted: true);
    addTearDown(db.close);
    final now = DateTime.now().toUtc();
    final dataSource = FakeUsageDataSource(
      permissionGranted: true,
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
          timestamp: now.subtract(const Duration(minutes: 10)),
        ),
        RawUsageEvent(
          packageName: 'com.example.one',
          type: RawUsageEventType.background,
          timestamp: now.subtract(const Duration(minutes: 5)),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(dataSource),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Refresh Data'));
    await tester.pumpAndSettle();

    expect(find.text('Usage data collected'), findsOneWidget);
    expect(find.text('1 records from 1 apps.'), findsOneWidget);
  });
}

Future<AppDatabase> _createDatabase({bool onboardingCompleted = false}) async {
  final db = AppDatabase(NativeDatabase.memory());
  if (onboardingCompleted) {
    await db
        .into(db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            settingKey: 'onboarding_completed',
            settingValue: 'true',
            updatedAt: DateTime.now().toUtc(),
          ),
        );
  }
  return db;
}
