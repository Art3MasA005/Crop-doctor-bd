import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/go_arrow.dart';
import '../../../widgets/icon_well.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';
import 'previous_scan_tile.dart';

/// Lime tile "How reliable is this?" with a shield and a dark arrow circle;
/// opens the reliability screen.
class ReliabilityTile extends StatelessWidget {
  const ReliabilityTile({super.key, required this.onTap});

  final VoidCallback onTap;

  static const _iconWell = 52.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return Pressable(
      onTap: onTap,
      semanticLabel: l10n.reliabilityTitle,
      child: Surface(
        recipe: AppSurfaces.limeGlass,
        borderRadius: BorderRadius.circular(AppRadius.tile),
        padding: PreviousScanTile.padding,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight:
                PreviousScanTile.minHeight -
                PreviousScanTile.padding.vertical -
                2 * Surface.inset(AppSurfaces.limeGlass),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const IconWell(size: _iconWell, child: LineIcon(LineGlyph.shield, size: 28, strokeWidth: 2)),
              const SizedBox(height: 6 + 6),
              Text(l10n.reliabilityTitle, style: AppType.uiTitleMd(lang)),
              const SizedBox(height: 6),
              Text(l10n.realFieldAccuracy, style: AppType.cropSubtitle(lang, color: AppColors.onLime)),
              const Spacer(),
              const SizedBox(height: 6),
              const Align(alignment: Alignment.centerRight, child: GoArrow()),
            ],
          ),
        ),
      ),
    );
  }
}
