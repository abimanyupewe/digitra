import 'package:drift/drift.dart';

import '../../domain/entities/app_theme_mode.dart';
import '../../domain/repositories/settings_repository.dart';
import '../database/app_database.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  static const _onboardingKey = 'onboarding_completed';
  static const _themeKey = 'theme_mode';

  final AppDatabase _db;

  @override
  Future<bool> isOnboardingCompleted() async {
    return await _read(_onboardingKey) == 'true';
  }

  @override
  Future<void> setOnboardingCompleted(bool value) {
    return _write(_onboardingKey, value ? 'true' : 'false');
  }

  @override
  Future<AppThemeMode> getThemeMode() async {
    final value = await _read(_themeKey);
    return AppThemeMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => AppThemeMode.system,
    );
  }

  @override
  Future<void> setThemeMode(AppThemeMode mode) {
    return _write(_themeKey, mode.name);
  }

  Future<String?> _read(String key) async {
    final row =
        await (_db.select(_db.appSettings)
              ..where((table) => table.settingKey.equals(key)))
            .getSingleOrNull();
    return row?.settingValue;
  }

  Future<void> _write(String key, String value) async {
    final now = DateTime.now().toUtc();
    await _db
        .into(_db.appSettings)
        .insert(
          AppSettingsCompanion.insert(
            settingKey: key,
            settingValue: value,
            updatedAt: now,
          ),
          mode: InsertMode.insertOrReplace,
        );
  }
}
