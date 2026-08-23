/// How much the model trusts its own answer.
///
/// The app never shows a raw percentage in the main flow (docs/DESIGN.md §3):
/// a number invites false precision on a model whose measured field accuracy
/// is 0.83, and whose weakest class sits far below that. Widgets take this
/// enum, never a double. The percentage appears in exactly one place --
/// Settings -> Model info, under an "advanced" heading.
enum Certainty {
  /// < 0.60. Routes to the Uncertain screen; no diagnosis is shown at all.
  notSure(segments: 1, bn: 'অনিশ্চিত', en: 'Not sure'),

  /// 0.60-0.85. Diagnosis shown, "consult an officer" prompt made prominent.
  likely(segments: 2, bn: 'সম্ভাব্য', en: 'Likely'),

  /// > 0.85. Diagnosis shown normally.
  fairlySure(segments: 3, bn: 'অনেকটা নিশ্চিত', en: 'Fairly sure');

  const Certainty({
    required this.segments,
    required this.bn,
    required this.en,
  });

  /// Filled segments of the three-segment band.
  final int segments;
  final String bn;
  final String en;

  /// Thresholds are the model's, not the designer's: 0.60 is
  /// `evaluation.confidence_threshold` in configs/config.yaml, and is the point
  /// the reported selective accuracy (0.96 on test_field) was measured at.
  static const uncertainBelow = 0.60;
  static const confidentAbove = 0.85;

  static Certainty fromConfidence(double c) {
    if (c < uncertainBelow) return Certainty.notSure;
    if (c <= confidentAbove) return Certainty.likely;
    return Certainty.fairlySure;
  }

  /// True when the app must refuse to name a disease.
  bool get suppressesDiagnosis => this == Certainty.notSure;
}
