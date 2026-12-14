import 'package:digitra/app.dart';
import 'package:digitra/data/database/app_database.dart';
import 'package:digitra/data/datasources/android_usage_datasource.dart';
import 'package:digitra/data/datasources/fake_usage_data_source.dart';
import 'package:digitra/domain/entities/app_usage.dart';
import 'package:digitra/domain/entities/dashboard_data.dart';
import 'package:digitra/presentation/dashboard/pages/home_page.dart';
import 'package:digitra/presentation/providers/app_providers.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_analytics_repository.dart';
import 'support/fake_dashboard_repository.dart';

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

  testWidgets('refresh stores usage and renders dashboard', (tester) async {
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

    expect(await db.select(db.usageRecords).get(), hasLength(1));

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('One'), findsOneWidget);
  });

  testWidgets('dashboard shows today, trend, and top applications', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final db = await _createDatabase(onboardingCompleted: true);
    addTearDown(db.close);
    await _seedApps(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(
            FakeUsageDataSource(permissionGranted: true),
          ),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    final today = tester.widget<Text>(find.byKey(const Key('today-duration')));
    expect(today.data, '1h');
    expect(find.text('Usage trend'), findsOneWidget);
    expect(find.textContaining('Updated'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Usage trend for the last 7 days')),
      findsOneWidget,
    );

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();

    expect(find.text('Most used applications'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('dashboard shows loading while first load is pending', (
    tester,
  ) async {
    final repository = FakeDashboardRepository(
      data: _fakeDashboard(),
      delay: const Duration(seconds: 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [dashboardRepositoryProvider.overrideWithValue(repository)],
        child: const MaterialApp(home: HomePage()),
      ),
    );
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('today-duration')), findsOneWidget);
  });

  testWidgets('dashboard error can retry', (tester) async {
    final db = await _createDatabase(onboardingCompleted: true);
    addTearDown(db.close);
    final repository = FakeDashboardRepository(data: _fakeDashboard())
      ..error = Exception('boom');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(
            FakeUsageDataSource(permissionGranted: true),
          ),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
          dashboardRepositoryProvider.overrideWithValue(repository),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Could not load dashboard.'), findsOneWidget);

    repository.error = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('today-duration')), findsOneWidget);

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('App A'), findsOneWidget);
  });

  testWidgets('application list supports search', (tester) async {
    final db = await _createDatabase(onboardingCompleted: true);
    addTearDown(db.close);
    await _seedApps(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          usageDataSourceProvider.overrideWithValue(
            FakeUsageDataSource(permissionGranted: true),
          ),
          analyticsRepositoryProvider.overrideWithValue(
            const FakeAnalyticsRepository(),
          ),
        ],
        child: const DigitraApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.tap(find.text('See All'));
    await tester.pumpAndSettle();
    expect(find.text('Applications'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('Beta'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'beta');
    await tester.pumpAndSettle();

    expect(find.text('Beta'), findsOneWidget);
    expect(find.text('Alpha'), findsNothing);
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

Future<void> _seedApps(AppDatabase db) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final apps = [
    ('com.alpha', 'Alpha', 3600),
    ('com.beta', 'Beta', 1800),
    ('com.gamma', 'Gamma', 900),
  ];

  for (var index = 0; index < apps.length; index++) {
    final app = apps[index];
    final appId = await db
        .into(db.applications)
        .insert(
          ApplicationsCompanion.insert(
            packageName: app.$1,
            appName: app.$2,
            createdAt: now.toUtc(),
            updatedAt: now.toUtc(),
          ),
        );
    await db
        .into(db.usageRecords)
        .insert(
          UsageRecordsCompanion.insert(
            applicationId: appId,
            startTime: now.subtract(Duration(hours: index + 1)).toUtc(),
            endTime: now.subtract(Duration(hours: index)).toUtc(),
            durationSeconds: app.$3,
            recordedAt: now.toUtc(),
          ),
        );
  }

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
}

DashboardData _fakeDashboard() {
  final today = DateTime(2026, 1, 10);
  return DashboardData(
    todayDuration: const Duration(hours: 1),
    daily: List.generate(
      7,
      (index) => DailyUsage(
        date: today.subtract(Duration(days: 6 - index)),
        duration: index == 6 ? const Duration(hours: 1) : Duration.zero,
      ),
    ),
    applications: const [
      AppUsage(
        packageName: 'app.a',
        appName: 'App A',
        duration: Duration(hours: 1),
      ),
    ],
    lastUpdated: DateTime.utc(2026, 1, 10, 5),
  );
}
