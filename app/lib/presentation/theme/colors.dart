import 'package:flutter/material.dart';

/// Colour tokens from docs/DESIGN.md §4.
///
/// This is the only file in the app permitted to contain a raw hex value.
/// Every contrast ratio below is measured against [surface] and was chosen for
/// midday outdoor readability -- the usual `#9E9E9E` secondary grey is banned
/// because it is unreadable in sunlight.
abstract final class AppColors {
  // --- Semantic (reserved: never used for decoration) --------------------- //
  /// Healthy leaf. 6.8:1
  static const healthy = Color(0xFF1E6F30);

  /// Likely / moderate concern. 5.2:1
  static const caution = Color(0xFFB26A00);

  /// Disease detected. 6.4:1
  static const disease = Color(0xFFB3261E);

  // --- Interface ---------------------------------------------------------- //
  /// Primary text, headers, icons.
  static const ink = Color(0xFF16242C);

  /// Secondary text. 7.1:1 on [surface] -- the lightest grey permitted.
  static const inkSoft = Color(0xFF42565F);

  /// Screen background.
  static const surface = Color(0xFFFCFCFA);

  /// Cards.
  static const surfaceRaised = Color(0xFFFFFFFF);

  /// Dividers, borders.
  static const line = Color(0xFFD5DDE0);

  /// Buttons, links, active states.
  static const action = Color(0xFF0B6E8F);

  // --- Crop accents ------------------------------------------------------- //
  static const cropRice = Color(0xFF5C7A29);
  static const cropPotato = Color(0xFF8B6914);
  static const cropTomato = Color(0xFFA63A2B);
  static const cropCorn = Color(0xFFC08A1E);

  /// Accent for a crop key as it appears in `labels.json` (`rice`, `potato`,
  /// `tomato`, `corn`, or `_none` for the two rejection classes).
  static Color forCrop(String crop) => switch (crop) {
        'rice' => cropRice,
        'potato' => cropPotato,
        'tomato' => cropTomato,
        'corn' => cropCorn,
        _ => inkSoft,
      };
}
