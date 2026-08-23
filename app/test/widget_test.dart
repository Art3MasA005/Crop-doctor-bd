import 'package:flutter_test/flutter_test.dart';

import 'package:crop_disease_detector/domain/entities/certainty.dart';

void main() {
  group('Certainty', () {
    // The thresholds are the model's, not the designer's: 0.60 is
    // evaluation.confidence_threshold in configs/config.yaml, and is the point
    // the published selective accuracy was measured at. If these drift, the
    // number in the README stops describing what the app actually does.
    test('below 0.60 suppresses the diagnosis entirely', () {
      expect(Certainty.fromConfidence(0.0), Certainty.notSure);
      expect(Certainty.fromConfidence(0.599), Certainty.notSure);
      expect(Certainty.fromConfidence(0.599).suppressesDiagnosis, isTrue);
    });

    test('0.60 to 0.85 is shown, but flagged as likely', () {
      expect(Certainty.fromConfidence(0.60), Certainty.likely);
      expect(Certainty.fromConfidence(0.85), Certainty.likely);
      expect(Certainty.fromConfidence(0.72).suppressesDiagnosis, isFalse);
    });

    test('above 0.85 is shown normally', () {
      expect(Certainty.fromConfidence(0.851), Certainty.fairlySure);
      expect(Certainty.fromConfidence(1.0), Certainty.fairlySure);
    });

    test('band fills one segment per confidence step', () {
      expect(Certainty.notSure.segments, 1);
      expect(Certainty.likely.segments, 2);
      expect(Certainty.fairlySure.segments, 3);
    });
  });
}
