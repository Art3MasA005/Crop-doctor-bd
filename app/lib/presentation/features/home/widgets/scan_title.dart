import 'package:flutter/widgets.dart';

import '../../../../domain/entities/scan_record.dart';
import '../../../l10n/app_language.dart';
import '../../../l10n/labels.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/status_icon.dart';

enum ScanTitleSize { large, medium }

/// `.nm`: status icon (nudged 5 down) and the scan's title, 8 apart.
///
/// Diagnoses use the disease-name face (Baloo Da 2 for Bangla); refusals use
/// the UI face, because a refusal title is a message, not a name.
class ScanTitle extends StatelessWidget {
  const ScanTitle({super.key, required this.outcome, required this.size});

  final ScanOutcome outcome;
  final ScanTitleSize size;

  @override
  Widget build(BuildContext context) {
    final lang = context.appLanguage;
    final isRefusal = outcome is Refusal;
    final style = switch ((size, isRefusal)) {
      (ScanTitleSize.large, false) => AppType.diseaseLg(lang),
      (ScanTitleSize.large, true) => AppType.uiTitleLg(lang),
      (ScanTitleSize.medium, false) => AppType.diseaseMd(lang),
      (ScanTitleSize.medium, true) => AppType.uiTitleMd(lang),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 5),
          child: StatusIcon(StatusKind.of(outcome), size: size == ScanTitleSize.large ? 22 : 18),
        ),
        const SizedBox(width: 8),
        Flexible(child: Text(context.l10n.scanTitle(outcome), style: style)),
      ],
    );
  }
}
