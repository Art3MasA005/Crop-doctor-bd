import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/line_icon.dart';

/// `.note`: a caution-bordered note on a result ("The app is not sure about
/// this", "This looks like Potato, not Rice").
class CautionNote extends StatelessWidget {
  const CautionNote({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.cautionSurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.caution, width: 2),
      ),
      child: Padding(
        // 12 16 inside a 2 px border-box border.
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 3),
              child: LineIcon(LineGlyph.alert, strokeWidth: 2.2, color: AppColors.caution),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(text, style: AppType.note(context.appLanguage))),
          ],
        ),
      ),
    ),
  );
}
