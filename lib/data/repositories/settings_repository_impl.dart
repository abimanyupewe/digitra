import '../../domain/repositories/settings_repository.dart';
import '../database/app_database.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._db);

  static const _onboardingKey = 'onboarding_completed';

  final AppDatabase _db;

  @override
  Future<bool> isOnboardingCompleted() async {
    final row =
        await (_db.select(_db.appSettings)
              ..where((table) => table.settingKey.equals(_onboardingKey)))
            .getSingleOrNull();
    return row?.settingValue == 'true';
  }

  @override
  Future<void> setOnboardingCompleted(bool value) async {
    final now = DateTime.now().toUtc();
    final row =
        await (_db.select(_db.appSettings)
              ..where((table) => table.settingKey.equals(_onboardingKey)))
            .getSingleOrNull();

    if (row == null) {
      await _db
          .into(_db.appSettings)
          .insert(
            AppSettingsCompanion.insert(
              settingKey: _onboardingKey,
              settingValue: value ? 'true' : 'false',
              updatedAt: now,
            ),
          );
      return;
    }

    await _db
        .update(_db.appSettings)
        .replace(
          row.copyWith(settingValue: value ? 'true' : 'false', updatedAt: now),
        );
  }
}
