import 'package:flutter/widgets.dart';

import '../../../l10n/app_language.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/app_typography.dart';
import '../../../widgets/dashed_rrect_painter.dart';
import '../../../widgets/line_icon.dart';

/// `.ph`: a dashed box saying "Not verified yet".
///
/// Every detail section shows this until its content has been sourced from
/// a BRRI or DAE publication. The app never fills a gap with guessed advice,
/// so there is deliberately no text parameter.
class NotVerifiedPlaceholder extends StatelessWidget {
  const NotVerifiedPlaceholder({super.key});

  static const _radius = 20.0;
  static const _border = 1.5;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: const DashedRRectPainter(color: AppColors.dashed, width: _border, radius: _radius),
    child: Padding(
      padding: const EdgeInsets.fromLTRB(16 + _border, 14 + _border, 16 + _border, 14 + _border),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: LineIcon(LineGlyph.info, size: 22, strokeWidth: 2.2, color: AppColors.inkSoft),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(context.l10n.notVerifiedYet, style: AppType.placeholder(context.appLanguage))),
        ],
      ),
    ),
  );
}
