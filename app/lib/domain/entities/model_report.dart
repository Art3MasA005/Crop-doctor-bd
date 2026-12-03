import 'crop.dart';

/// The evaluation splits a published number can come from (project rule:
/// every accuracy figure names its split).
enum EvalSplit {
  testField('test_field'),
  testLab('test_lab');

  const EvalSplit(this.key);

  /// The split's name in `model_report.json` and on the screen's tag. It is
  /// an identifier, not prose, so it is never translated.
  final String key;
}

/// One measured rate, with where it was measured and on how many photos.
class Measurement {
  const Measurement({required this.rate, required this.sampleCount, required this.split});

  /// 0..1.
  final double rate;
  final int sampleCount;
  final EvalSplit split;
}

/// What the Reliability and Model info screens show, from the bundled
/// `model_report.json` (written by `make bundle`).
///
/// Every field is nullable on purpose: a value the evaluation did not
/// produce shows as "Not measured yet", never as a zero or a guess.
class ModelReport {
  const ModelReport({
    this.variant,
    this.inputSize,
    this.fieldAccuracy,
    this.labAccuracy,
    this.labFieldGap,
    this.fieldAccuracyByCrop = const {},
    this.notALeafRecall,
    this.unsupportedCropRecall,
  });

  /// Nothing measured: the asset is missing or unreadable.
  static const empty = ModelReport();

  /// `int8`, `float16` or `float32`.
  final String? variant;

  /// Square input side in pixels.
  final int? inputSize;

  final Measurement? fieldAccuracy;
  final Measurement? labAccuracy;

  /// Lab accuracy minus field accuracy, 0..1. Only meaningful with both.
  final double? labFieldGap;

  /// Field accuracy per crop. A crop with no field photos is absent.
  final Map<Crop, Measurement> fieldAccuracyByCrop;

  /// How often a photo of something that is not a leaf was turned down.
  final Measurement? notALeafRecall;

  /// How often a leaf of an unsupported crop was turned down. Kept apart
  /// from [notALeafRecall] (invariant 6), and it may come from a different
  /// split: in v1 it is measured on lab photos only.
  final Measurement? unsupportedCropRecall;
}
