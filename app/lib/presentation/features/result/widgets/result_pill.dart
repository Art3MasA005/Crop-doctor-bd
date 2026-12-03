import 'package:flutter/widgets.dart';

import '../../../theme/app_colors.dart';
import '../../../theme/app_surfaces.dart';
import '../../../widgets/line_icon.dart';
import '../../../widgets/pressable.dart';
import '../../../widgets/surface.dart';

enum PillTone {
  /// Inside a sheet: white .55, white .9 border, white top highlight.
  plain,

  /// "What to do": lime glass.
  lime,

  /// "Consult an officer": caution surface with a 2 px caution border.
  warn,

  /// Disease detail's Certainty pill: white card fill on the glass recipe,
  /// with a pill-grey icon circle.
  card,
}

/// `.pill`: a 56 icon circle, then text, then an optional trailing widget.
/// 78 high at least, fully rounded.
class ResultPill extends StatelessWidget {
  const ResultPill({
    super.key,
    required this.icon,
    required this.child,
    this.tone = PillTone.plain,
    this.iconSize = 26,
    this.iconStroke = 2,
    this.trailing,
    this.onTap,
    this.semanticLabel,
    this.blur = false,
    this.minHeight = 78,
  });

  final LineGlyph? icon;
  final Widget child;
  final PillTone tone;
  final double iconSize;
  final double iconStroke;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Tips pills keep the glass blur; the result sheet's pills do not.
  final bool blur;
  final double minHeight;

  /// Leading circle (`.pic`, `.num`): white .85 with a white top highlight.
  static const iconCircle = 56.0;

  SurfaceRecipe get _recipe => switch (tone) {
    PillTone.plain => SurfaceRecipe(
      base: AppColors.sheetPillFill,
      border: AppColors.sheetBorder,
      highlight: AppColors.white,
      blur: blur,
    ),
    PillTone.lime => AppSurfaces.limeGlass,
    PillTone.warn => const SurfaceRecipe(base: AppColors.cautionSurface, border: AppColors.caution),
    PillTone.card => SurfaceRecipe(
      base: AppColors.card,
      border: AppColors.glassBorder,
      highlight: AppColors.glassHighlight,
      shadows: AppSurfaces.glass.shadows,
      blur: true,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    final borderWidth = tone == PillTone.warn ? 2.0 : 1.0;
    final pill = Surface(
      recipe: recipe,
      borderWidth: borderWidth,
      borderRadius: BorderRadius.circular(minHeight / 2),
      padding: const EdgeInsets.fromLTRB(10, 10, 18, 10),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight - 20 - 2 * Surface.inset(recipe, borderWidth)),
        child: Row(
          children: [
            if (icon != null) ...[
              IconWell(
                size: iconCircle,
                color: tone == PillTone.card ? AppColors.pill : AppColors.iconWell,
                child: LineIcon(
                  icon!,
                  size: iconSize,
                  strokeWidth: iconStroke,
                  color: tone == PillTone.warn ? AppColors.caution : AppColors.ink,
                ),
              ),
              const SizedBox(width: 14),
            ],
            Expanded(child: child),
            ?trailing,
          ],
        ),
      ),
    );
    if (onTap == null) return pill;
    return Pressable(onTap: onTap, semanticLabel: semanticLabel, child: pill);
  }
}

/// `.pic` / `.num`: a white .85 circle with a white top highlight.
class IconWell extends StatelessWidget {
  const IconWell({super.key, required this.size, required this.child, this.color = AppColors.iconWell});

  final double size;
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Surface(
    recipe: SurfaceRecipe(base: color, highlight: AppColors.white),
    borderRadius: BorderRadius.circular(size / 2),
    child: SizedBox.square(
      dimension: size,
      child: Center(child: child),
    ),
  );
}
