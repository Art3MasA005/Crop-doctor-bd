import 'package:flutter/widgets.dart';

import '../theme/app_surfaces.dart';

/// Paints a [SurfaceRecipe] behind [child].
///
/// One BackdropFilter per surface, never per child (handoff, "Surfaces").
class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.recipe,
    required this.borderRadius,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.borderWidth = 1,
  });

  final SurfaceRecipe recipe;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final double borderWidth;
  final Widget child;

  /// Space the border takes on each side (CSS border-box). Contents with a
  /// fixed design size subtract twice this so the outer box keeps that size.
  static double inset(SurfaceRecipe recipe, [double borderWidth = 1]) => recipe.border == null ? 0 : borderWidth;

  @override
  Widget build(BuildContext context) {
    final border = recipe.border;
    Widget content = DecoratedBox(
      decoration: BoxDecoration(color: recipe.base, borderRadius: borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: recipe.sheen, borderRadius: borderRadius),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            border: border == null ? null : Border.all(color: border, width: borderWidth),
          ),
          child: CustomPaint(
            foregroundPainter: recipe.highlight == null
                ? null
                : InsetHighlightPainter(color: recipe.highlight!, borderRadius: borderRadius),
            // CSS boxes are border-box: the border takes layout space too.
            child: Padding(padding: padding.add(EdgeInsets.all(inset(recipe, borderWidth))), child: child),
          ),
        ),
      ),
    );

    if (recipe.blur) {
      content = BackdropFilter(filter: AppSurfaces.backdrop(), child: content);
    }

    return CustomPaint(
      painter: recipe.shadows.isEmpty ? null : OuterShadowPainter(recipe.shadows, borderRadius),
      child: ClipRRect(borderRadius: borderRadius, child: content),
    );
  }
}

/// CSS `box-shadow`: painted only outside the border box.
///
/// Flutter's BoxShadow fills the whole rectangle under the box, which shows
/// through a translucent glass fill as a grey smudge in the middle of the
/// card. CSS never paints a shadow under its own box, so this clips it out.
class OuterShadowPainter extends CustomPainter {
  const OuterShadowPainter(this.shadows, this.borderRadius);

  final List<BoxShadow> shadows;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final box = borderRadius.toRRect(Offset.zero & size);
    canvas.save();
    canvas.clipPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(box.outerRect.inflate(size.longestSide + 200)),
        Path()..addRRect(box),
      ),
    );
    for (final shadow in shadows) {
      final rrect = box.shift(shadow.offset).inflate(shadow.spreadRadius);
      canvas.drawRRect(rrect, shadow.toPaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OuterShadowPainter oldDelegate) =>
      oldDelegate.shadows != shadows || oldDelegate.borderRadius != borderRadius;
}

/// CSS `box-shadow: inset 0 1px 0 <color>`: a 1 px crescent along the top
/// edge that follows the corner radius. Flutter has no inset shadows, and a
/// top-only Border cannot be combined with a radius.
class InsetHighlightPainter extends CustomPainter {
  const InsetHighlightPainter({required this.color, required this.borderRadius});

  final Color color;
  final BorderRadius borderRadius;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = borderRadius.toRRect(Offset.zero & size);
    final path = Path.combine(
      PathOperation.difference,
      Path()..addRRect(outer),
      Path()..addRRect(outer.shift(const Offset(0, 1))),
    );
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(InsetHighlightPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.borderRadius != borderRadius;
}
