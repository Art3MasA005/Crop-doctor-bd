import 'package:flutter/widgets.dart';

import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../motion/sway.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/certainty_band.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/scan_art.dart';
import '../../../widgets/surface.dart';
import 'scan_title.dart';

/// "Last scan" card: title column (at most 62% wide), a stats row under a
/// hairline, and the leaf cut-out overflowing the top-right corner.
class LastScanHero extends StatelessWidget {
  const LastScanHero({super.key, required this.record, required this.onTap});

  final ScanRecord record;
  final VoidCallback onTap;

  /// Room above the card for the cut-out to overflow into.
  static const overflowTop = 30.0;
  static const _padding = 22.0;
  static const _textWidthFraction = 0.62;
  static const _artSize = Size(150, 214);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    final outcome = record.outcome;
    return Pressable(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Surface(
            recipe: AppSurfaces.glass,
            borderRadius: BorderRadius.circular(AppRadius.hero),
            padding: const EdgeInsets.all(_padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: _textWidthFraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.lastScan, style: AppType.caption(lang)),
                      const SizedBox(height: 8),
                      ScanTitle(outcome: outcome, size: ScanTitleSize.large),
                      if (record.crop != null) ...[
                        const SizedBox(height: 8),
                        Text(l10n.crop(record.crop!), style: AppType.cropSubtitle(lang)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                _Stats(record: record),
              ],
            ),
          ),
          Positioned(
            right: -2,
            top: -48,
            width: _artSize.width,
            height: _artSize.height,
            child: IgnorePointer(
              child: Sway(
                period: 7,
                origin: const Alignment(0.1, 1),
                child: ScanArt(image: record.image),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Band and certainty words | date and "Scanned".
class _Stats extends StatelessWidget {
  const _Stats({required this.record});

  final ScanRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = context.appLanguage;
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CertaintyBand(certainty: record.certainty),
                    const SizedBox(height: 6),
                    Text(l10n.certainty(record.certainty), style: AppType.value(lang)),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              const SizedBox(width: 1, child: ColoredBox(color: AppColors.line)),
              const SizedBox(width: 18),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatScanDate(context, record.scannedAt), style: AppType.value(lang)),
                    const SizedBox(height: 6),
                    Text(l10n.scanned, style: AppType.label(lang)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
