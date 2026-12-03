import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/segmented_control.dart';
import 'detail_section.dart';
import 'not_verified_placeholder.dart';

enum TreatmentType { organic, chemical }

/// "What to do": Organic | Chemical, then the placeholder. Chemical adds the
/// source line, because a chemical treatment is never shown without one.
class TreatmentSection extends StatelessWidget {
  const TreatmentSection({super.key, required this.type, required this.onChanged});

  final TreatmentType type;
  final ValueChanged<TreatmentType> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return DetailSection(
      title: l10n.whatToDo,
      children: [
        SegmentedControl<TreatmentType>(
          values: TreatmentType.values,
          selected: type,
          semanticLabel: l10n.treatmentType,
          labelOf: (t) => switch (t) {
            TreatmentType.organic => l10n.treatmentOrganic,
            TreatmentType.chemical => l10n.treatmentChemical,
          },
          onChanged: onChanged,
        ),
        const NotVerifiedPlaceholder(),
        if (type == TreatmentType.chemical) Text(l10n.sourceNotAdded, style: AppType.sourceLine(context.appLanguage)),
      ],
    );
  }
}
