import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_language.dart';
import '../../../providers/language_controller.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/list_card.dart';

/// Language (shows the current one; tapping switches), My scans, How
/// reliable is this?, Settings.
class ProfileLinks extends ConsumerWidget {
  const ProfileLinks({super.key, required this.onMyScans, required this.onReliability, required this.onSettings});

  final VoidCallback onMyScans;
  final VoidCallback onReliability;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final other = context.appLanguage == AppLanguage.bn ? AppLanguage.en : AppLanguage.bn;
    return ListCard(
      rows: [
        ListRow(
          glyph: LineGlyph.globe,
          title: l10n.language,
          subtitle: l10n.currentLanguageName,
          trailing: l10n.otherLanguageName,
          trailingStyle: AppType.label(other),
          onTap: () => ref.read(languageProvider.notifier).toggle(),
        ),
        ListRow(glyph: LineGlyph.clock, title: l10n.myScans, onTap: onMyScans),
        ListRow(glyph: LineGlyph.shield, title: l10n.reliabilityTitle, onTap: onReliability),
        ListRow(glyph: LineGlyph.gear, title: l10n.settings, onTap: onSettings),
      ],
    );
  }
}
