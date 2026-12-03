import 'dart:typed_data';

import '../entities/prediction.dart';

/// Turns a leaf photo into a [Prediction]. Implemented by the on-device
/// TFLite model; widgets never see the interpreter.
abstract interface class DiseaseClassifier {
  /// [imageBytes] is an encoded JPEG or PNG, exactly as captured.
  Future<Prediction> classify(Uint8List imageBytes);

  void dispose();
}
