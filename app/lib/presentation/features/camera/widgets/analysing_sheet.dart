import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/glass_sheet.dart';
import 'skeleton_bars.dart';

/// `.sheet.an`: pulsing skeleton bars and "Checking the leaf…".
class AnalysingSheet extends StatelessWidget {
  const AnalysingSheet({super.key});

  @override
  Widget build(BuildContext context) => GlassSheet(
    padding: EdgeInsets.fromLTRB(24, 30, 24, 40 + MediaQuery.paddingOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(alignment: Alignment.centerLeft, child: SkeletonBars()),
        const SizedBox(height: 14),
        Semantics(
          liveRegion: true,
          child: Text(context.l10n.checkingLeaf, style: AppType.sheetTitle(context.appLanguage)),
        ),
      ],
    ),
  );
}
