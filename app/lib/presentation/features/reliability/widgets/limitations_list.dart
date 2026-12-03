import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/status_icon.dart';
import '../../result/widgets/result_pill.dart';

/// "What the app can't do": the handoff's three limits, then the model
/// card's, in words a farmer can act on. The model card is the source; a
/// limit is never added here that is not written there.
class LimitationsList extends StatelessWidget {
  const LimitationsList({super.key});

  static const _gap = 10.0;
  static const _well = 46.0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final limits = [
      l10n.reliabilityLimitCrops,
      l10n.reliabilityLimitOneLeaf,
      l10n.reliabilityLimitOneDisease,
      l10n.reliabilityLimitEarly,
      l10n.reliabilityLimitSeverity,
      l10n.reliabilityLimitTomato,
      l10n.reliabilityLimitFieldData,
      l10n.reliabilityLimitOfficer,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, limit) in limits.indexed) ...[
          if (i > 0) const SizedBox(height: _gap),
          ResultPill(
            icon: null,
            blur: true,
            minHeight: 66,
            child: Row(
              children: [
                const IconWell(size: _well, color: AppColors.pill, child: StatusIcon(StatusKind.refusal, size: 24)),
                const SizedBox(width: 14),
                Expanded(child: Text(limit, style: AppType.body(context.appLanguage))),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
