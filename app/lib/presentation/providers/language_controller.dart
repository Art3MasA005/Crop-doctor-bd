import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/language.dart';
import '../widgets/screen_cross_fade.dart';
import 'dependencies.dart';

/// The active app language. Switching cross-fades the whole screen into the
/// new language (handoff: "Same depth ... language change | fade | 400 ms").
class LanguageController extends Notifier<Language> {
  @override
  Language build() => ref.watch(settingsRepositoryProvider).language;

  Future<void> switchTo(Language language) async {
    if (language == state) return;
    ref.read(screenCrossFadeProvider).captureOutgoingFrame();
    state = language;
    await ref.read(changeLanguageProvider)(language);
  }

  Future<void> toggle() => switchTo(state.other);
}

final languageProvider = NotifierProvider<LanguageController, Language>(LanguageController.new);
