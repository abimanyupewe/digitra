import '../entities/app_theme_mode.dart';

abstract interface class SettingsRepository {
  Future<bool> isOnboardingCompleted();

  Future<void> setOnboardingCompleted(bool value);

  Future<AppThemeMode> getThemeMode();

  Future<void> setThemeMode(AppThemeMode mode);
}
