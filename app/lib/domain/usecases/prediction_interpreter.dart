import '../entities/certainty.dart';
import '../entities/crop.dart';
import '../entities/prediction.dart';
import '../entities/scan_record.dart';

/// What the app concludes from one model output, before it is saved.
class Interpretation {
  const Interpretation(this.outcome, this.alternatives);

  final ScanOutcome outcome;

  /// Other crop classes, best first, as model label names.
  final List<String> alternatives;
}

/// Turns a raw [Prediction] into what the farmer is shown.
///
/// The order of the rules matters and is the honest one:
///
/// 1. Below the confidence threshold the answer is "Not sure", whatever the
///    top class is. A low-confidence `not_a_leaf` is not evidence that the
///    photo is not a leaf.
/// 2. A confident `not_a_leaf` and a confident `other_plant` stay separate
///    refusals: one asks for a leaf, the other says the crop is not supported
///    (the two are never merged).
/// 3. Otherwise the top class is a diagnosis with its certainty.
abstract final class PredictionInterpreter {
  static Interpretation interpret(Prediction prediction) {
    final top = prediction.top.label;
    final cropClasses = [
      for (final scored in prediction.topThree)
        if (!scored.label.isRejection) scored.label,
    ];

    if (prediction.certainty.suppressesDiagnosis) {
      final guess = top.isRejection ? null : _diagnosis(top, Certainty.notSure);
      return Interpretation(Refusal(RefusalReason.notSure, bestGuess: guess), [
        for (final label in cropClasses)
          if (label.name != guess?.classId) label.name,
      ]);
    }

    if (top.isNotALeaf) return const Interpretation(Refusal(RefusalReason.notALeaf), []);
    if (top.isOtherPlant) return const Interpretation(Refusal(RefusalReason.unsupportedCrop), []);

    return Interpretation(_diagnosis(top, prediction.certainty), [
      for (final label in cropClasses)
        if (label.name != top.name) label.name,
    ]);
  }

  static Diagnosis _diagnosis(DiseaseClass label, Certainty certainty) {
    final crop = Crop.fromLabel(label.crop);
    if (crop == null) {
      throw StateError('Model class ${label.name} has no supported crop: labels.json is out of sync');
    }
    return Diagnosis(classId: label.name, crop: crop, certainty: certainty);
  }
}
