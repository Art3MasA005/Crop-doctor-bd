import 'package:crop_disease_detector/domain/entities/certainty.dart';
import 'package:crop_disease_detector/domain/entities/crop.dart';
import 'package:crop_disease_detector/domain/entities/prediction.dart';
import 'package:crop_disease_detector/domain/entities/scan_record.dart';
import 'package:crop_disease_detector/domain/usecases/prediction_interpreter.dart';
import 'package:flutter_test/flutter_test.dart';

DiseaseClass label(String name) =>
    DiseaseClass(index: 0, name: name, crop: name.contains('___') ? name.split('___').first : '_none', bnName: '');

Prediction predict(List<(String, double)> ranked) {
  final scored = [for (final (name, c) in ranked) ScoredClass(label(name), c)];
  return Prediction(top: scored.first, topThree: scored, latencyMs: 0);
}

void main() {
  test('a confident crop class is a diagnosis; the rest become alternatives', () {
    final result = PredictionInterpreter.interpret(
      predict([('potato___late_blight', 0.91), ('potato___early_blight', 0.05), ('other_plant', 0.02)]),
    );
    final dx = result.outcome as Diagnosis;
    expect(dx.classId, 'potato___late_blight');
    expect(dx.crop, Crop.potato);
    expect(dx.certainty, Certainty.fairlySure);
    expect(result.alternatives, ['potato___early_blight'], reason: 'rejection classes are never alternatives');
  });

  test('between the thresholds the diagnosis is shown as Likely', () {
    final result = PredictionInterpreter.interpret(predict([('rice___brown_spot', 0.7), ('rice___healthy', 0.2)]));
    expect((result.outcome as Diagnosis).certainty, Certainty.likely);
  });

  test('below 0.60 the app is not sure, and keeps the best guess for Show anyway', () {
    final result = PredictionInterpreter.interpret(
      predict([('rice___brown_spot', 0.45), ('rice___leaf_blast', 0.3), ('rice___healthy', 0.1)]),
    );
    final refusal = result.outcome as Refusal;
    expect(refusal.reason, RefusalReason.notSure);
    expect(refusal.bestGuess?.classId, 'rice___brown_spot');
    expect(refusal.bestGuess?.certainty, Certainty.notSure, reason: 'Show anyway uses one segment');
    expect(result.alternatives, ['rice___leaf_blast', 'rice___healthy']);
  });

  test('not_a_leaf and other_plant stay two different refusals', () {
    final notLeaf = PredictionInterpreter.interpret(predict([('not_a_leaf', 0.95), ('other_plant', 0.03)]));
    final other = PredictionInterpreter.interpret(predict([('other_plant', 0.88), ('not_a_leaf', 0.05)]));
    expect((notLeaf.outcome as Refusal).reason, RefusalReason.notALeaf);
    expect((other.outcome as Refusal).reason, RefusalReason.unsupportedCrop);
    expect(notLeaf.alternatives, isEmpty);
    expect(other.alternatives, isEmpty);
  });

  test('a low-confidence rejection is Not sure, with nothing to show anyway', () {
    final result = PredictionInterpreter.interpret(predict([('not_a_leaf', 0.4), ('tomato___healthy', 0.35)]));
    final refusal = result.outcome as Refusal;
    expect(refusal.reason, RefusalReason.notSure);
    expect(refusal.bestGuess, isNull);
  });
}
