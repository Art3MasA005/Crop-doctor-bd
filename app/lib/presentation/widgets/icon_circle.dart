import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import 'line_icon.dart';

/// `.lic`: a 46 pill-coloured circle holding a line icon, at the start of a
/// list row or a card heading.
class IconCircle extends StatelessWidget {
  const IconCircle(this.glyph, {super.key});

  final LineGlyph glyph;

  @override
  Widget build(BuildContext context) => Container(
    width: AppSize.listIcon,
    height: AppSize.listIcon,
    decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.pill),
    alignment: Alignment.center,
    child: LineIcon(glyph, size: 22, strokeWidth: 2),
  );
}
