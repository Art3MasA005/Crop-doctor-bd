import 'package:flutter/widgets.dart';

import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/scan_art.dart';
import '../../../widgets/surface.dart';
import 'certainty_line.dart';
import 'scan_title.dart';

/// One scan in a list: 74 px picture, title, small band, "Crop · date".
class ScanRowCard extends StatelessWidget {
  const ScanRowCard({super.key, required this.record, required this.onTap});

  final ScanRecord record;
  final VoidCallback onTap;

  static const _art = 74.0;
  static const _artRadius = 20.0;
  static const _artInset = 6.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final date = formatScanDate(context, record.scannedAt);
    final crop = record.crop;
    final meta = crop == null ? date : '${l10n.crop(crop)} · $date';
    return Pressable(
      onTap: onTap,
      child: Surface(
        recipe: AppSurfaces.glass,
        borderRadius: BorderRadius.circular(AppRadius.row),
        padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(_artRadius),
              child: SizedBox.square(
                dimension: _art,
                child: switch (record.image) {
                  PhotoScanImage() => ScanArt(image: record.image, shadow: false),
                  IllustrationScanImage() => ColoredBox(
                    color: AppColors.pill,
                    child: Padding(
                      padding: const EdgeInsets.all(_artInset),
                      child: ScanArt(image: record.image, shadow: false),
                    ),
                  ),
                },
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ScanTitle(outcome: record.outcome, size: ScanTitleSize.medium),
                  const SizedBox(height: 6),
                  CertaintyLine(certainty: record.certainty),
                  const SizedBox(height: 6),
                  Text(meta, style: AppType.meta(context.appLanguage)),
                ],
              ),
            ),
            const SizedBox(width: 14),
            const LineIcon(LineGlyph.chevronRight, size: 22),
          ],
        ),
      ),
    );
  }
}
