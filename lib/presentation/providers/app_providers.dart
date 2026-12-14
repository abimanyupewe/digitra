import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../data/datasources/android_usage_datasource.dart';
import '../../data/datasources/fake_usage_data_source.dart';
import '../../data/repositories/analytics_repository_impl.dart';
import '../../data/repositories/dashboard_repository_impl.dart';
import '../../data/repositories/history_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../data/repositories/usage_repository_impl.dart';
import '../../domain/entities/app_theme_mode.dart';
import '../../domain/entities/collection_result.dart';
import '../../domain/entities/dashboard_data.dart';
import '../../domain/entities/history_data.dart';
import '../../domain/entities/history_period.dart';
import '../../domain/entities/usage_permission_status.dart';
import '../../domain/repositories/analytics_repository.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../../domain/repositories/history_repository.dart';
import '../../domain/repositories/settings_repository.dart';
import '../../domain/repositories/usage_repository.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

const _useFakeUsage = bool.fromEnvironment('DIGITRA_FAKE_USAGE');

final usageDataSourceProvider = Provider<AndroidUsageDataSource>((ref) {
  return _useFakeUsage ? FakeUsageDataSource() : AndroidUsageDataSource();
});

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final usageRepositoryProvider = Provider<UsageRepository>(
  (ref) => UsageRepositoryImpl(
    ref.watch(appDatabaseProvider),
    ref.watch(usageDataSourceProvider),
    excludedPackage: 'com.example.digitra',
  ),
);

final analyticsRepositoryProvider = Provider<AnalyticsRepository>(
  (ref) => AnalyticsRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final dashboardRepositoryProvider = Provider<DashboardRepository>(
  (ref) => DashboardRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final historyRepositoryProvider = Provider<HistoryRepository>(
  (ref) => HistoryRepositoryImpl(ref.watch(appDatabaseProvider)),
);

final historyProvider = FutureProvider.family<HistoryData, HistoryPeriod>(
  (ref, period) =>
      ref.read(historyRepositoryProvider).loadHistory(period),
);

final dashboardProvider =
    AsyncNotifierProvider<DashboardNotifier, DashboardData>(
      DashboardNotifier.new,
    );

class DashboardNotifier extends AsyncNotifier<DashboardData> {
  @override
  Future<DashboardData> build() {
    return ref.read(dashboardRepositoryProvider).loadDashboard();
  }

  Future<void> refresh() async {
    state = const AsyncLoading<DashboardData>();
    state = await AsyncValue.guard(
      () => ref.read(dashboardRepositoryProvider).loadDashboard(),
    );
  }
}

final appThemeModeProvider =
    AsyncNotifierProvider<AppThemeModeNotifier, AppThemeMode>(
      AppThemeModeNotifier.new,
    );

class AppThemeModeNotifier extends AsyncNotifier<AppThemeMode> {
  @override
  Future<AppThemeMode> build() {
    return ref.read(settingsRepositoryProvider).getThemeMode();
  }

  Future<void> setMode(AppThemeMode mode) async {
    state = await AsyncValue.guard(() async {
      await ref.read(settingsRepositoryProvider).setThemeMode(mode);
      return mode;
    });
  }
}

final onboardingCompletedProvider =
    AsyncNotifierProvider<OnboardingCompletedNotifier, bool>(
      OnboardingCompletedNotifier.new,
    );

class OnboardingCompletedNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() {
    return ref.read(settingsRepositoryProvider).isOnboardingCompleted();
  }

  Future<void> complete() async {
    await ref.read(settingsRepositoryProvider).setOnboardingCompleted(true);
    state = const AsyncData(true);
  }
}

final usagePermissionProvider =
    AsyncNotifierProvider<UsagePermissionNotifier, UsagePermissionStatus>(
      UsagePermissionNotifier.new,
    );

class UsagePermissionNotifier extends AsyncNotifier<UsagePermissionStatus> {
  bool _wasGranted = false;

  @override
  Future<UsagePermissionStatus> build() => _check();

  Future<UsagePermissionStatus> _check() async {
    try {
      final granted = await ref
          .read(usageDataSourceProvider)
          .checkUsagePermission();
      if (granted) {
        _wasGranted = true;
        return UsagePermissionStatus.granted;
      }
      return _wasGranted
          ? UsagePermissionStatus.revoked
          : UsagePermissionStatus.notGranted;
    } catch (_) {
      return UsagePermissionStatus.unableToVerify;
    }
  }

  Future<void> refresh() async {
    state = await AsyncValue.guard(_check);
  }

  Future<void> openSettings() {
    return ref.read(usageDataSourceProvider).openUsageSettings();
  }
}

final collectionProvider =
    AsyncNotifierProvider<CollectionNotifier, CollectionResult?>(
      CollectionNotifier.new,
    );

class CollectionNotifier extends AsyncNotifier<CollectionResult?> {
  @override
  Future<CollectionResult?> build() async => null;

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final result = await ref.read(usageRepositoryProvider).collectUsage();
      await ref.read(analyticsRepositoryProvider).refreshAnalytics();
      return result;
    });
  }
}
