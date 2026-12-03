import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/go_arrow.dart';
import '../../../widgets/icon_well.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';

/// `.lcard`: the large lime "How reliable is this?" card. It is the most
/// prominent thing in Settings on purpose: showing the field accuracy is
/// the point of the project (PRD S6).
class ReliabilityCard extends StatelessWidget {
  const ReliabilityCard({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _gap = 12.0;
  static const _iconWell = 52.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return Pressable(
      onTap: onTap,
      semanticLabel: '${l10n.reliabilityTitle} ${l10n.reliabilityCardBody}',
      child: Surface(
        recipe: AppSurfaces.limeGlass,
        borderRadius: BorderRadius.circular(AppRadius.limeCard),
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const IconWell(size: _iconWell, child: LineIcon(LineGlyph.shield, size: 28, strokeWidth: 2)),
                const SizedBox(width: 14),
                Expanded(child: Text(l10n.reliabilityTitle, style: AppType.uiTitleLg(lang))),
              ],
            ),
            const SizedBox(height: _gap),
            Text(l10n.reliabilityCardBody, style: AppType.limeCardBody(lang)),
            const SizedBox(height: _gap),
            const Align(alignment: Alignment.centerRight, child: GoArrow()),
          ],
        ),
      ),
    );
  }
}
