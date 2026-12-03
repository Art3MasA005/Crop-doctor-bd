import 'package:flutter/widgets.dart';

import '../../../../domain/usecases/tally_scans.dart';
import '../../../l10n/app_language.dart';
import '../../../theme/app_layout.dart';
import '../../../theme/app_surfaces.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/surface.dart';

/// `.g3`: Scans, Diseases found, Healthy as three equal glass cards, gap 10.
/// All three take the height of the tallest, as CSS grid rows do.
class ScanTallyRow extends StatelessWidget {
  const ScanTallyRow({super.key, required this.tally});

  final ScanTally tally;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = [
      (tally.scans, l10n.statScans),
      (tally.diseases, l10n.statDiseasesFound),
      (tally.healthy, l10n.statHealthy),
    ];
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cards.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: _Kpi(count: cards[i].$1, label: cards[i].$2),
            ),
          ],
        ],
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.count, required this.label});

  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    final number = localizedDigits(context, '$count');
    return Semantics(
      label: '$number $label',
      excludeSemantics: true,
      child: Surface(
        recipe: AppSurfaces.glass,
        borderRadius: BorderRadius.circular(AppRadius.kpi),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(number, style: AppType.kpi),
            const SizedBox(height: 2),
            Text(label, style: AppType.kpiLabel(context.appLanguage)),
          ],
        ),
      ),
    );
  }
}
