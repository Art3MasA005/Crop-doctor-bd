import 'dart:ui';

import '../../../theme/app_colors.dart';

/// One leaf instance: SVG `translate(x y) rotate(deg) scale(s)` of the
/// prototype's `#lf` symbol, filled with a two-tone [tone].
class FoliageLeaf {
  const FoliageLeaf(this.x, this.y, this.degrees, this.scale, this.tone);
  final double x;
  final double y;
  final double degrees;
  final double scale;
  final List<Color> tone;
}

class FoliageDot {
  const FoliageDot(this.x, this.y, this.radius, this.color);
  final double x;
  final double y;
  final double radius;
  final Color color;
}

/// A group that sways about [pivot]: `rotate(<degrees>)` at 50% of [period]
/// seconds, started [offset] seconds in (a negative CSS delay).
class FoliageGroup {
  const FoliageGroup({
    required this.pivot,
    required this.degrees,
    required this.period,
    this.offset = 0,
    this.leavesBefore = const [],
    this.stem,
    this.stemColor,
    this.stemWidth = 0,
    this.leaves = const [],
    this.dots = const [],
  });

  final Offset pivot;
  final double degrees;
  final double period;
  final double offset;

  /// Leaves painted under [stem] (only the left cluster has one).
  final List<FoliageLeaf> leavesBefore;
  final Path? stem;
  final Color? stemColor;
  final double stemWidth;
  final List<FoliageLeaf> leaves;
  final List<FoliageDot> dots;
}

/// A seed that floats by (8, -14) and from .35 to full opacity.
class FoliageSeed {
  const FoliageSeed(this.x, this.y, this.radius, this.color, this.period, this.offset);
  final double x;
  final double y;
  final double radius;
  final Color color;
  final double period;
  final double offset;
}

/// The prototype's FOLIAGE, in its 390 x 260 viewBox, painted back to front.
abstract final class Foliage {
  static const viewBox = Size(390, 260);
  static const sunCenter = Offset(318, 34);
  static const sunRadius = 120.0;

  static const _deep = AppColors.leafDeep;
  static const _mid = AppColors.leafMid;
  static const _soft = AppColors.leafSoft;
  static const _lime = AppColors.leafLime;
  static const _pale = AppColors.leafPale;
  static const _mist = AppColors.leafMist;

  static final groups = <FoliageGroup>[
    const FoliageGroup(
      pivot: Offset(195, 0),
      degrees: -2.2,
      period: 9,
      offset: 3,
      leaves: [
        FoliageLeaf(118, -26, 196, 2, _pale),
        FoliageLeaf(168, -12, 150, 1.3, _mist),
        FoliageLeaf(212, -34, 168, 1.8, _mist),
        FoliageLeaf(296, -20, 214, 1.6, _pale),
      ],
    ),
    FoliageGroup(
      pivot: Offset.zero,
      degrees: 2.4,
      period: 6.5,
      leavesBefore: const [FoliageLeaf(0, 40, 170, 1.4, _mid)],
      stem: Path()
        ..moveTo(-12, -12)
        ..cubicTo(30, 30, 60, 80, 74, 160),
      stemColor: AppColors.leafDeep[1],
      stemWidth: 3.2,
      leaves: const [
        FoliageLeaf(8, 6, 214, 1.3, _deep),
        FoliageLeaf(30, 34, 128, 1.05, _mid),
        FoliageLeaf(48, 66, 224, 0.95, _soft),
        FoliageLeaf(62, 100, 140, 0.8, _deep),
        FoliageLeaf(70, 132, 220, 0.65, _soft),
        FoliageLeaf(74, 160, 182, 0.5, _lime),
      ],
    ),
    FoliageGroup(
      pivot: const Offset(252, 0),
      degrees: 2.4,
      period: 5.5,
      offset: 2,
      stem: Path()
        ..moveTo(252, -6)
        ..cubicTo(240, 36, 276, 58, 262, 98)
        ..cubicTo(252, 128, 272, 146, 266, 172)
        ..cubicTo(262, 190, 270, 200, 268, 214),
      stemColor: AppColors.leafMid[0],
      stemWidth: 2.4,
      leaves: const [
        FoliageLeaf(247, 28, 232, 0.42, _deep),
        FoliageLeaf(270, 60, 128, 0.44, _mid),
        FoliageLeaf(257, 100, 234, 0.4, _deep),
        FoliageLeaf(269, 138, 136, 0.38, _soft),
        FoliageLeaf(264, 176, 228, 0.34, _mid),
        FoliageLeaf(268, 212, 190, 0.3, _lime),
      ],
      dots: const [
        FoliageDot(278, 82, 3.6, AppColors.lime),
        FoliageDot(249, 124, 3, AppColors.lime),
        FoliageDot(276, 160, 2.6, AppColors.lime),
      ],
    ),
    const FoliageGroup(
      pivot: Offset(390, 0),
      degrees: -2.2,
      period: 7.5,
      leaves: [
        FoliageLeaf(300, -8, 178, 1.25, _soft),
        FoliageLeaf(334, 2, 204, 1.6, _mid),
        FoliageLeaf(368, 8, 160, 1.9, _deep),
        FoliageLeaf(394, 52, 128, 1.35, _mid),
        FoliageLeaf(340, 150, 230, 0.5, _deep),
        FoliageLeaf(352, 112, 206, 0.78, _lime),
        FoliageLeaf(384, 150, 168, 0.66, _soft),
      ],
    ),
  ];

  static final seeds = <FoliageSeed>[
    FoliageSeed(150, 120, 2.4, AppColors.leafLime[1], 6, 0),
    FoliageSeed(196, 70, 1.8, AppColors.leafSoft[0], 7.5, 2),
    FoliageSeed(118, 168, 1.6, AppColors.leafLime[1], 9, 4),
    const FoliageSeed(226, 150, 2.2, AppColors.lime, 7.5, 2),
    FoliageSeed(310, 188, 1.8, AppColors.leafSoft[0], 9, 4),
  ];

  /// `#lf`: two leaf halves, a midrib and four side veins, tip at (0, -86).
  static final leafLeft = Path()
    ..moveTo(0, 0)
    ..cubicTo(-20, -16, -26, -50, 0, -86)
    ..close();
  static final leafRight = Path()
    ..moveTo(0, 0)
    ..cubicTo(20, -16, 26, -50, 0, -86)
    ..close();
  static final midrib = Path()
    ..moveTo(0, -4)
    ..cubicTo(1, -30, 1, -56, 0, -80);
  static final veins = Path()
    ..moveTo(0, -26)
    ..lineTo(-11, -38)
    ..moveTo(0, -44)
    ..lineTo(-12, -56)
    ..moveTo(0, -26)
    ..lineTo(10, -37)
    ..moveTo(0, -44)
    ..lineTo(11, -55);
}
