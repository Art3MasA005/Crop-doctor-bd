import '../entities/language.dart';

/// App preferences that survive a restart.
abstract interface class SettingsRepository {
  Language get language;

  Future<void> saveLanguage(Language language);
}
