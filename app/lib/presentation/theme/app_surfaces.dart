import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import 'app_colors.dart';
import 'css.dart';

/// One surface recipe from the handoff ("Surfaces, glass and shadows").
///
/// A surface is painted as: drop shadow outside the clip -> optional backdrop
/// blur -> base fill -> sheen gradient -> 1 px border -> 1 px inner top
/// highlight. Keeping the recipe as data lets one widget paint all of them.
class SurfaceRecipe {
  const SurfaceRecipe({
    required this.base,
    this.sheen,
    this.border,
    this.highlight,
    this.shadows = const [],
    this.blur = false,
  });

  final Color base;
  final Gradient? sheen;
  final Color? border;
  final Color? highlight;
  final List<BoxShadow> shadows;
  final bool blur;

  SurfaceRecipe withBorder(Color? color) =>
      SurfaceRecipe(base: base, sheen: sheen, border: color, highlight: highlight, shadows: shadows, blur: blur);
}

abstract final class AppSurfaces {
  /// White glass: hero card, tiles, rows, chips, round buttons, nav, toast.
  static final glass = SurfaceRecipe(
    base: AppColors.glassFill,
    sheen: Css.linear(
      135,
      const [AppColors.glassSheenStart, AppColors.glassSheenMid, AppColors.glassSheenEnd],
      const [0, 0.55, 1],
    ),
    border: AppColors.glassBorder,
    highlight: AppColors.glassHighlight,
    shadows: [Css.shadow(0, 14, 30, -22, AppColors.glassShadow)],
    blur: true,
  );

  /// Lime glass: Scan button, lime tile, empty-state icon circle.
  static final limeGlass = SurfaceRecipe(
    base: AppColors.limeGlassFill,
    sheen: Css.linear(135, const [AppColors.limeGlassSheen, AppColors.clearWhite], const [0, 0.55]),
    border: AppColors.limeGlassBorder,
    highlight: AppColors.limeGlassHighlight,
    shadows: [Css.shadow(0, 16, 30, -20, AppColors.limeShadow)],
    blur: true,
  );

  /// Dark: primary buttons, selected chips, the "go" arrow circle.
  static final dark = SurfaceRecipe(
    base: AppColors.darkBottom,
    sheen: Css.linear(180, const [AppColors.darkTop, AppColors.darkBottom]),
    highlight: AppColors.darkHighlight,
    shadows: [Css.shadow(0, 14, 26, -16, AppColors.darkShadow)],
  );

  /// Auth screens are flat: white, a 1 px grey border, no glass, no shadow.
  static const authFlat = SurfaceRecipe(base: AppColors.white, border: AppColors.authBorder);

  /// CSS `backdrop-filter: blur(24px) saturate(170%)`. Blur runs first, then
  /// saturation, exactly as CSS applies a filter list.
  static ui.ImageFilter backdrop({double sigma = 24, double saturation = 1.7}) => ui.ImageFilter.compose(
    outer: ui.ColorFilter.matrix(_saturationMatrix(saturation)),
    inner: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
  );

  /// The CSS Filter Effects `saturate()` matrix.
  static List<double> _saturationMatrix(double s) => [
    0.213 + 0.787 * s,
    0.715 - 0.715 * s,
    0.072 - 0.072 * s,
    0,
    0,
    0.213 - 0.213 * s,
    0.715 + 0.285 * s,
    0.072 - 0.072 * s,
    0,
    0,
    0.213 - 0.213 * s,
    0.715 - 0.715 * s,
    0.072 + 0.928 * s,
    0,
    0,
    0,
    0,
    0,
    1,
    0,
  ];
}
