import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import 'line_icon.dart';
import 'pressable.dart';
import 'surface.dart';

/// 56 x 56 circle with a 24 px icon (stroke 2.3). Glass in the app, flat
/// white with a grey border on the auth screens.
class RoundIconButton extends StatelessWidget {
  const RoundIconButton({
    super.key,
    required this.glyph,
    required this.semanticLabel,
    required this.onPressed,
    this.flat = false,
    this.active,
    this.strokeWidth = 2.3,
  });

  final LineGlyph glyph;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final bool flat;

  /// For a toggle (the camera torch): on is dark with a lime icon and an ink
  /// border (`.rbtn.on`). Null for a plain button.
  final bool? active;

  /// 2.3 for most icons; the camera's close and torch icons use 2.2.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final on = active ?? false;
    final recipe = on
        ? AppSurfaces.dark.withBorder(AppColors.ink)
        : flat
        ? AppSurfaces.authFlat
        : AppSurfaces.glass;
    return Pressable(
      onTap: onPressed,
      semanticLabel: semanticLabel,
      selected: active,
      child: Surface(
        recipe: recipe,
        borderRadius: BorderRadius.circular(AppSize.roundButton / 2),
        child: SizedBox.square(
          dimension: AppSize.roundButton - 2 * Surface.inset(recipe),
          child: Center(
            child: LineIcon(glyph, strokeWidth: strokeWidth, color: on ? AppColors.lime : AppColors.ink),
          ),
        ),
      ),
    );
  }
}
