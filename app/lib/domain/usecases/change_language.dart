import '../entities/language.dart';
import '../repositories/settings_repository.dart';

class ChangeLanguage {
  const ChangeLanguage(this._repository);

  final SettingsRepository _repository;

  Future<void> call(Language language) => _repository.saveLanguage(language);
}
