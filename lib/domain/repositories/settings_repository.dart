abstract interface class SettingsRepository {
  Future<bool> isOnboardingCompleted();

  Future<void> setOnboardingCompleted(bool value);
}
