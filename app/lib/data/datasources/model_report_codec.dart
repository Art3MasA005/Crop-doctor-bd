import '../../domain/entities/crop.dart';
import '../../domain/entities/model_report.dart';

/// Reads `model_report.json`, as written by `src/export/report.py`.
///
/// Each number is looked up under its split's key and carries that split
/// from then on, so the screen's tag can never disagree with the data.
abstract final class ModelReportCodec {
  static const supportedSchema = 1;

  static ModelReport decode(Map<String, dynamic> json) {
    if (json['schema_version'] != supportedSchema) {
      throw FormatException('Unsupported model_report schema: ${json['schema_version']}');
    }
    final model = json['model'] as Map<String, dynamic>? ?? const {};
    final field = _split(json, EvalSplit.testField);
    final lab = _split(json, EvalSplit.testLab);
    return ModelReport(
      variant: model['variant'] as String?,
      inputSize: model['image_size'] as int?,
      fieldAccuracy: _accuracy(field, EvalSplit.testField),
      labAccuracy: _accuracy(lab, EvalSplit.testLab),
      labFieldGap: (json['lab_field_gap'] as num?)?.toDouble(),
      fieldAccuracyByCrop: _byCrop(field, EvalSplit.testField),
      notALeafRecall: _rejection('not_a_leaf', field, lab),
      unsupportedCropRecall: _rejection('other_plant', field, lab),
    );
  }

  static Map<String, dynamic> _split(Map<String, dynamic> json, EvalSplit split) =>
      json[split.key] as Map<String, dynamic>? ?? const {};

  static Measurement? _accuracy(Map<String, dynamic> section, EvalSplit split) {
    final rate = section['accuracy'] as num?;
    final n = section['n'] as int?;
    if (rate == null || n == null) return null;
    return Measurement(rate: rate.toDouble(), sampleCount: n, split: split);
  }

  static Map<Crop, Measurement> _byCrop(Map<String, dynamic> section, EvalSplit split) => {
    for (final row in (section['per_crop'] as List? ?? const []).cast<Map<String, dynamic>>())
      ?Crop.fromLabel(row['crop'] as String): Measurement(
        rate: (row['accuracy'] as num).toDouble(),
        sampleCount: row['n'] as int,
        split: split,
      ),
  };

  /// Field first: when field photos of a rejection class exist, that is the
  /// number that matters. Otherwise the lab one, tagged as lab.
  static Measurement? _rejection(String className, Map<String, dynamic> field, Map<String, dynamic> lab) {
    for (final (section, split) in [(field, EvalSplit.testField), (lab, EvalSplit.testLab)]) {
      final row = (section['rejection'] as Map<String, dynamic>?)?[className] as Map<String, dynamic>?;
      if (row != null) {
        return Measurement(rate: (row['recall'] as num).toDouble(), sampleCount: row['n'] as int, split: split);
      }
    }
    return null;
  }
}
