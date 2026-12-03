import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../domain/entities/language.dart';
import '../../../l10n/app_language.dart';
import '../../../providers/language_controller.dart';
import '../../../theme/app_motion.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/icon_circle.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/segmented_control.dart';
import '../../../widgets/stat_card.dart';

/// "Language" with the English | বাংলা switch.
///
/// The handoff orders the motion: the indicator slides first (550 ms
/// spring), and 320 ms after the tap the whole screen cross-fades into the
/// new language. So the tapped value is held here for those 320 ms before
/// the app language changes.
class LanguageCard extends ConsumerStatefulWidget {
  const LanguageCard({super.key});

  @override
  ConsumerState<LanguageCard> createState() => _LanguageCardState();
}

class _LanguageCardState extends ConsumerState<LanguageCard> {
  Language? _pending;
  Timer? _switch;

  @override
  void dispose() {
    _switch?.cancel();
    super.dispose();
  }

  void _choose(Language language) {
    final controller = ref.read(languageProvider.notifier);
    _switch?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.switchTo(language);
      return;
    }
    setState(() => _pending = language);
    _switch = Timer(AppDurations.languageSwitchDelay, () {
      // switchTo captures the outgoing frame before the language changes,
      // and the rebuild that follows shows the new one; no setState needed.
      _pending = null;
      controller.switchTo(language);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final Language selected = _pending ?? ref.watch(languageProvider);
    return StatCard(
      children: [
        Row(
          children: [
            const IconCircle(LineGlyph.globe),
            const SizedBox(width: 14),
            Expanded(child: Text(l10n.language, style: AppType.value(context.appLanguage))),
          ],
        ),
        SegmentedControl<Language>(
          values: const [Language.en, Language.bn],
          selected: selected,
          labelOf: (language) => switch (language) {
            Language.en => l10n.languageNameEnglish,
            Language.bn => l10n.languageNameBangla,
          },
          onChanged: _choose,
          semanticLabel: l10n.language,
        ),
      ],
    );
  }
}
