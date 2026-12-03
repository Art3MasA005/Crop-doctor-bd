import 'package:flutter/widgets.dart';

import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../motion/sway.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/scan_art.dart';
import '../../../widgets/surface.dart';
import 'certainty_line.dart';
import 'scan_title.dart';

/// The scan before the last one: cut-out overflowing the top, the title
/// pushed 92 down under it, crop, and a small band.
class PreviousScanTile extends StatelessWidget {
  const PreviousScanTile({super.key, required this.record, required this.onTap});

  final ScanRecord record;
  final VoidCallback onTap;

  static const minHeight = 236.0;
  static const padding = EdgeInsets.fromLTRB(16, 18, 16, 16);
  static const _titleTop = 92.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return Pressable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Surface(
              recipe: AppSurfaces.glass,
              borderRadius: BorderRadius.circular(AppRadius.tile),
              child: const SizedBox.expand(),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: padding.add(EdgeInsets.all(Surface.inset(AppSurfaces.glass))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: _titleTop),
                  ScanTitle(outcome: record.outcome, size: ScanTitleSize.medium),
                  if (record.crop != null) ...[
                    const SizedBox(height: 6),
                    Text(l10n.crop(record.crop!), style: AppType.cropSubtitle(lang)),
                  ],
                  const SizedBox(height: 6),
                  CertaintyLine(certainty: record.certainty),
                ],
              ),
            ),
          ),
          Positioned(
            right: -4,
            top: -34,
            width: 96,
            height: 140,
            child: IgnorePointer(
              child: Sway(
                period: 8,
                offset: 3,
                origin: Alignment.bottomCenter,
                child: ScanArt(image: record.image),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
