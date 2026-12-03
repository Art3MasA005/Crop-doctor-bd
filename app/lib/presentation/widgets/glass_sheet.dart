import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_layout.dart';
import '../theme/app_surfaces.dart';
import '../theme/css.dart';
import 'surface.dart';

/// The bottom sheet of the camera and result screens (`.sheet`).
///
/// 180deg white gradient over a backdrop blur (sigma 30, saturation 1.8),
/// a 1 px white top border, a 1 px inner highlight under it, and a soft
/// shadow cast upwards. Only the top corners are rounded.
class GlassSheet extends StatelessWidget {
  const GlassSheet({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.top = AppColors.sheetTop,
    this.bottom = AppColors.sheetBottom,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Gradient ends: the result sheet is more opaque than the camera's.
  final Color top;
  final Color bottom;

  static const _radius = BorderRadius.vertical(top: Radius.circular(AppRadius.sheet));
  static const borderWidth = 1.0;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: OuterShadowPainter([Css.shadow(0, -24, 40, -32, AppColors.sheetShadow)], _radius),
    child: ClipRRect(
      borderRadius: _radius,
      child: BackdropFilter(
        filter: AppSurfaces.backdrop(sigma: 30, saturation: 1.8),
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: Css.linear(180, [top, bottom]), borderRadius: _radius),
          child: CustomPaint(
            foregroundPainter: const _TopEdgePainter(),
            // CSS border-box: the top border takes a pixel of layout.
            child: Padding(
              padding: padding.add(const EdgeInsets.only(top: borderWidth)),
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

/// `border-top: 1px` (white .9) and the `inset 0 1px 0` highlight (white
/// .95) just inside it. Both follow the rounded corners and taper to nothing
/// at the sides, as a CSS top border does.
class _TopEdgePainter extends CustomPainter {
  const _TopEdgePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final outer = GlassSheet._radius.toRRect(Offset.zero & size);
    Path band(double from, double to) => Path.combine(
      PathOperation.difference,
      Path()..addRRect(outer.shift(Offset(0, from))),
      Path()..addRRect(outer.shift(Offset(0, to))),
    );
    canvas.save();
    canvas.clipRRect(outer);
    canvas.drawPath(band(0, 1), Paint()..color = AppColors.sheetBorder);
    canvas.drawPath(band(1, 2), Paint()..color = AppColors.glassHighlight);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_TopEdgePainter oldDelegate) => false;
}
