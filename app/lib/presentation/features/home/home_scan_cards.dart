import 'package:flutter/widgets.dart';

import '../../../domain/entities/scan_record.dart';
import '../../l10n/app_language.dart';
import 'widgets/last_scan_hero.dart';
import 'widgets/previous_scan_tile.dart';
import 'widgets/reliability_tile.dart';
import 'widgets/scan_row_card.dart';
import 'widgets/section_header.dart';

/// The populated part of Home, one widget per staggered block:
/// the latest scan as the hero, the one before it beside the reliability
/// tile, then up to two more as "Recent" rows.
List<Widget> homeScanCards(
  BuildContext context,
  List<ScanRecord> records, {
  required ValueChanged<ScanRecord> onOpenScan,
  required VoidCallback onReliability,
  required VoidCallback onSeeAll,
}) {
  final l10n = context.l10n;
  final reliability = ReliabilityTile(onTap: onReliability);
  final recent = records.skip(2).take(2).toList();
  return [
    Padding(
      padding: const EdgeInsets.only(top: LastScanHero.overflowTop),
      child: LastScanHero(record: records.first, onTap: () => onOpenScan(records.first)),
    ),
    Padding(
      // `.duo { margin-top: 28px }`: room for the tile cut-out.
      padding: const EdgeInsets.only(top: 28),
      child: records.length > 1
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: PreviousScanTile(record: records[1], onTap: () => onOpenScan(records[1])),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: reliability),
                ],
              ),
            )
          // With a single scan the reliability tile sits alone in its column,
          // keeping the grid's width rather than stretching across.
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Spacer(),
                  const SizedBox(width: 14),
                  Expanded(child: reliability),
                ],
              ),
            ),
    ),
    if (recent.isNotEmpty) SectionHeader(title: l10n.recent, action: l10n.seeAll, onAction: onSeeAll),
    for (final record in recent) ScanRowCard(record: record, onTap: () => onOpenScan(record)),
  ];
}
