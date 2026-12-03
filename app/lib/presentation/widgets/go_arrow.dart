import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_surfaces.dart';
import 'line_icon.dart';
import 'surface.dart';

/// `.go`: the 44 dark circle with a lime arrow in the corner of a lime card.
/// Decoration only; the whole card is the tap target.
class GoArrow extends StatelessWidget {
  const GoArrow({super.key});

  static const _size = 44.0;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: AppSurfaces.dark,
    borderRadius: BorderRadius.circular(_size / 2),
    child: const SizedBox.square(
      dimension: _size,
      child: Center(child: LineIcon(LineGlyph.arrowRight, size: 22, strokeWidth: 2.4, color: AppColors.lime)),
    ),
  );
}
