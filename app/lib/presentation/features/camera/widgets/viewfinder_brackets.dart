import 'package:flutter/widgets.dart';

import '../../../theme/app_colors.dart';
import 'scan_line.dart';

/// The four corner brackets over the preview (290 x 290), with the lime scan
/// line sweeping inside them while a photo is checked.
class ViewfinderBrackets extends StatelessWidget {
  const ViewfinderBrackets({super.key, required this.scanning});

  final bool scanning;

  static const size = 290.0;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      clipBehavior: Clip.none,
      children: [
        const Positioned.fill(child: CustomPaint(painter: _BracketsPainter())),
        if (scanning) const Positioned.fill(child: ScanLine()),
      ],
    ),
  );
}

/// `bracketSvg()`: four arcs, arm 46, corner radius 16, in a 290 viewBox.
/// Ink .45 at width 9 underneath, white at width 6 on top, round caps.
class _BracketsPainter extends CustomPainter {
  const _BracketsPainter();

  static const _shadeWidth = 9.0;
  static const _strokeWidth = 6.0;
  static const _radius = Radius.circular(16);

  static Path _corners() => Path()
    // M6 52V22a16 16 0 0 1 16-16h30
    ..moveTo(6, 52)
    ..lineTo(6, 22)
    ..arcToPoint(const Offset(22, 6), radius: _radius)
    ..lineTo(52, 6)
    // M238 6h30a16 16 0 0 1 16 16v30
    ..moveTo(238, 6)
    ..lineTo(268, 6)
    ..arcToPoint(const Offset(284, 22), radius: _radius)
    ..lineTo(284, 52)
    // M284 238v30a16 16 0 0 1-16 16h-30
    ..moveTo(284, 238)
    ..lineTo(284, 268)
    ..arcToPoint(const Offset(268, 284), radius: _radius)
    ..lineTo(238, 284)
    // M52 284H22a16 16 0 0 1-16-16v-30
    ..moveTo(52, 284)
    ..lineTo(22, 284)
    ..arcToPoint(const Offset(6, 268), radius: _radius)
    ..lineTo(6, 238);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / ViewfinderBrackets.size);
    final path = _corners();
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas.drawPath(path, stroke(AppColors.bracketShade, _shadeWidth));
    canvas.drawPath(path, stroke(AppColors.white, _strokeWidth));
  }

  @override
  bool shouldRepaint(_BracketsPainter oldDelegate) => false;
}
