import 'package:flutter/material.dart';

import 'colors.dart';

/// Type scale from docs/DESIGN.md §5.
///
/// This is the only file permitted to construct a raw [TextStyle].
///
/// Line heights are deliberately tall. Bengali needs 1.6-1.7 where Latin is
/// fine at 1.4: the matra sits above the x-height and conjuncts stack below the
/// baseline, so 1.4 causes visible collision. Nothing is lighter than w400 --
/// hairline weights disappear in sunlight.
abstract final class AppType {
  /// Bengali + Latin in one family. Used *only* for the diagnosis name.
  static const displayFamily = 'BalooDa2';

  /// Designed for Bengali UI, ships a matching Latin.
  static const bodyFamily = 'HindSiliguri';

  static const display = TextStyle(
    fontFamily: displayFamily,
    fontSize: 32,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const title = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 24,
    height: 1.45,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  static const heading = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 20,
    height: 1.5,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );

  /// Treatment instructions.
  static const bodyLg = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 18,
    height: 1.65,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static const body = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 17,
    height: 1.65,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  static const label = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 15,
    height: 1.5,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );

  /// Timestamps. The minimum permitted size -- nothing smaller ships.
  static const caption = TextStyle(
    fontFamily: bodyFamily,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.inkSoft,
  );
}

/// Spacing from docs/DESIGN.md §6. 4dp base grid.
abstract final class AppSpace {
  static const base = 4.0;
  static const screenPadding = 20.0;
  static const cardPadding = 20.0;
  static const cardGap = 16.0;

  /// 56dp against Material's 48dp -- the extra 8dp is for wet fingers.
  static const touchTarget = 56.0;
  static const shutter = 76.0;
}
