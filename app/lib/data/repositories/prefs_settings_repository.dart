import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/language.dart';
import '../../domain/repositories/settings_repository.dart';

class PrefsSettingsRepository implements SettingsRepository {
  const PrefsSettingsRepository(this._prefs);

  final SharedPreferences _prefs;

  static const _languageKey = 'settings.v1.language';

  @override
  Language get language => Language.fromCode(_prefs.getString(_languageKey));

  @override
  Future<void> saveLanguage(Language language) => _prefs.setString(_languageKey, language.name);
}
