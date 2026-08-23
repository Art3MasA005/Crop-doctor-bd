import 'certainty.dart';

/// One class the model can emit, as listed in `assets/models/labels.json`.
class DiseaseClass {
  const DiseaseClass({
    required this.index,
    required this.name,
    required this.crop,
    required this.bnName,
  });

  final int index;

  /// Canonical name, e.g. `rice___brown_spot`, `not_a_leaf`, `other_plant`.
  final String name;

  /// `rice` | `potato` | `tomato` | `corn` | `_none`
  final String crop;
  final String bnName;

  factory DiseaseClass.fromJson(Map<String, dynamic> json) => DiseaseClass(
        index: json['index'] as int,
        name: json['name'] as String,
        crop: json['crop'] as String,
        bnName: json['bn_name'] as String,
      );

  /// The two rejection classes mean different things and must never be merged:
  /// `not_a_leaf` means "point at a leaf", `other_plant` means "this crop is
  /// not supported yet". They lead to different screens and different user
  /// actions.
  bool get isNotALeaf => name == 'not_a_leaf';
  bool get isOtherPlant => name == 'other_plant';
  bool get isRejection => isNotALeaf || isOtherPlant;

  /// Healthy classes are named `<crop>___healthy`.
  bool get isHealthy => name.endsWith('___healthy');
}

/// A single scored class.
class ScoredClass {
  const ScoredClass(this.label, this.confidence);

  final DiseaseClass label;
  final double confidence;
}

/// The result of one inference pass.
class Prediction {
  const Prediction({
    required this.top,
    required this.topThree,
    required this.latencyMs,
  });

  final ScoredClass top;

  /// Ranked, highest first. Includes [top] at position 0.
  final List<ScoredClass> topThree;

  /// Wall-clock inference time, measured inside the isolate. Surfaced in debug
  /// builds and in Settings -> Model info.
  final int latencyMs;

  double get confidence => top.confidence;

  Certainty get certainty => Certainty.fromConfidence(top.confidence);

  /// True when the app must not name a disease -- either the model is unsure,
  /// or it actively recognised something it cannot diagnose.
  bool get shouldRouteToUncertain =>
      certainty.suppressesDiagnosis || top.label.isRejection;
}
