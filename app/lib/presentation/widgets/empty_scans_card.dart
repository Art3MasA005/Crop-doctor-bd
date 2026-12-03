import 'package:flutter/widgets.dart';

import '../../domain/entities/crop.dart';
import '../l10n/app_language.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import '../theme/app_typography.dart';
import 'crop_icon.dart';
import 'line_icon.dart';
import 'surface.dart';

/// No scans saved yet (`.empty`): a glass card, a lime circle, "No scans
/// yet", one line of body and the four supported crops. Home shows it with
/// a leaf, History with a clock.
class EmptyScansCard extends StatelessWidget {
  const EmptyScansCard({super.key, required this.glyph, required this.body});

  final LineGlyph glyph;
  final String body;

  /// `.empty { margin-top: 6px }`, on top of the column gap.
  static const topMargin = 6.0;
  static const _icon = 64.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    const gap = SizedBox(height: 14);
    return Padding(
      padding: const EdgeInsets.only(top: topMargin),
      child: Surface(
        recipe: AppSurfaces.glass,
        borderRadius: BorderRadius.circular(AppRadius.hero),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Surface(
              recipe: AppSurfaces.limeGlass,
              borderRadius: BorderRadius.circular(_icon / 2),
              child: SizedBox.square(
                dimension: _icon - 2 * Surface.inset(AppSurfaces.limeGlass),
                child: Center(child: LineIcon(glyph, size: 30, strokeWidth: 2)),
              ),
            ),
            gap,
            Text(l10n.noScansYet, style: AppType.sheetTitle(lang)),
            gap,
            Text(body, style: AppType.body(lang)),
            gap,
            Row(
              children: [
                for (final crop in Crop.values) ...[
                  if (crop != Crop.values.first) const SizedBox(width: 8),
                  CropIcon(crop),
                ],
              ],
            ),
            gap,
            Text(l10n.worksOn, style: AppType.caption(lang)),
          ],
        ),
      ),
    );
  }
}
